#!/usr/bin/env python3
"""Local IPA re-sign helper for macOS.

Uses a user-exported Apple Development .p12 and matching development profile.
It never contacts Apple, asks for an Apple Account password, or uploads signing
material. Personal Team certificate/profile creation remains an Apple/Xcode step.
"""
from __future__ import annotations

import argparse
import datetime as dt
import getpass
import hashlib
import os
import plistlib
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path


def run(args: list[str], *, capture: bool = False) -> str:
    p = subprocess.run(args, text=True, stdout=subprocess.PIPE if capture else None,
                       stderr=subprocess.PIPE if capture else None)
    if p.returncode:
        detail = (p.stderr or p.stdout or "").strip() if capture else ""
        raise RuntimeError(f"コマンドに失敗しました: {Path(args[0]).name}\n{detail}")
    return p.stdout if capture else ""


def require(name: str) -> str:
    path = shutil.which(name)
    if not path:
        raise RuntimeError(f"必要なmacOSコマンドがありません: {name}")
    return path


def decode_profile(profile: Path) -> dict:
    raw = run(["/usr/bin/security", "cms", "-D", "-i", str(profile)], capture=True)
    return plistlib.loads(raw.encode())


def get_identity(keychain: str) -> tuple[str, str]:
    out = run(["/usr/bin/security", "find-identity", "-v", "-p", "codesigning", keychain], capture=True)
    matches = re.findall(r"([0-9A-F]{40}) \"([^\"]+)\"", out)
    if not matches:
        raise RuntimeError("有効なコード署名証明書がありません。.p12の内容と期限を確認してください。")
    return matches[0]


def cert_fingerprint(p12: Path, p12_password: str, temp: Path) -> str:
    certs = run(["/usr/bin/openssl", "pkcs12", "-in", str(p12), "-clcerts", "-nokeys",
                 "-passin", "pass:" + p12_password], capture=True)
    pem = temp / "identity.pem"
    der = temp / "identity.der"
    pem.write_text(certs)
    run(["/usr/bin/openssl", "x509", "-in", str(pem), "-outform", "DER", "-out", str(der)])
    return hashlib.sha1(der.read_bytes()).hexdigest().upper()


def bundle_info(ipa: Path) -> tuple[str, str]:
    with zipfile.ZipFile(ipa) as z:
        bad = z.testzip()
        if bad:
            raise RuntimeError(f"IPAのZIP検査に失敗しました: {bad}")
        apps = [n for n in z.namelist() if n.startswith("Payload/") and n.endswith(".app/Info.plist")]
        if len(apps) != 1:
            raise RuntimeError(f"Payload内のアプリが1個ではありません: {len(apps)}")
        info = plistlib.loads(z.read(apps[0]))
        bundle = info.get("CFBundleIdentifier")
        executable = info.get("CFBundleExecutable")
        if not bundle or not executable:
            raise RuntimeError("Info.plistにBundle IDまたは実行ファイル名がありません")
        return bundle, apps[0].rsplit("/", 1)[0]


def main() -> int:
    ap = argparse.ArgumentParser(description="Apple Development素材を使ってIPAをローカル再署名")
    ap.add_argument("--ipa", required=True, type=Path)
    ap.add_argument("--p12", required=True, type=Path)
    ap.add_argument("--profile", required=True, type=Path)
    ap.add_argument("--udid", required=True, help="Provisioning Profileに登録済みの端末UDID")
    ap.add_argument("--output", type=Path, help="出力IPA（省略時は *_signed.ipa）")
    ns = ap.parse_args()

    for tool in ("security", "codesign", "openssl", "ditto"):
        require(tool)
    for p in (ns.ipa, ns.p12, ns.profile):
        if not p.is_file():
            raise RuntimeError(f"ファイルがありません: {p}")
    if ns.ipa.resolve() == (ns.output or ns.ipa.with_name(ns.ipa.stem + "_signed.ipa")).resolve():
        raise RuntimeError("入力IPAと出力IPAは別のファイルにしてください")

    output = (ns.output or ns.ipa.with_name(ns.ipa.stem + "_signed.ipa")).expanduser().resolve()
    if output.exists():
        raise RuntimeError(f"出力先が既に存在します。上書きしません: {output}")

    p12_password = getpass.getpass(".p12のパスワード（画面には表示されません）: ")
    profile = decode_profile(ns.profile)
    expiration = profile.get("ExpirationDate")
    if not expiration or expiration.replace(tzinfo=None) <= dt.datetime.now():
        raise RuntimeError("Provisioning Profileが期限切れ、または有効期限を確認できません")
    teams = profile.get("TeamIdentifier") or []
    if not teams:
        raise RuntimeError("ProfileからTeam IDを取得できません")
    team = teams[0]
    app_id = (profile.get("Entitlements") or {}).get("application-identifier", "")
    bundle, app_rel = bundle_info(ns.ipa)
    allowed = app_id.split(".", 1)[1] if "." in app_id else ""
    if not (app_id == f"{team}.{bundle}" or (allowed.endswith("*") and bundle.startswith(allowed[:-1]))):
        raise RuntimeError(f"Bundle IDがProfileと一致しません: {bundle} / {app_id}")
    devices = profile.get("ProvisionedDevices") or []
    if ns.udid not in devices:
        raise RuntimeError("指定UDIDがProfileに登録されていません。端末登録済みのDevelopment Profileが必要です")
    if profile.get("ProvisionsAllDevices"):
        raise RuntimeError("Enterprise配布Profileはこのツールでは扱いません")

    with tempfile.TemporaryDirectory(prefix="esignx-") as td:
        temp = Path(td)
        keychain = str(temp / "esignx.keychain-db")
        keypass = hashlib.sha256(os.urandom(32)).hexdigest()
        try:
            run(["/usr/bin/security", "create-keychain", "-p", keypass, keychain])
            run(["/usr/bin/security", "set-keychain-settings", "-lut", "3600", keychain])
            run(["/usr/bin/security", "unlock-keychain", "-p", keypass, keychain])
            run(["/usr/bin/security", "import", str(ns.p12), "-k", keychain, "-P", p12_password,
                 "-T", "/usr/bin/codesign"])
            run(["/usr/bin/security", "set-key-partition-list", "-S", "apple-tool:,apple:", "-s",
                 "-k", keypass, keychain])
            identity, identity_name = get_identity(keychain)
            fingerprint = cert_fingerprint(ns.p12, p12_password, temp)
            if fingerprint != identity:
                raise RuntimeError("読み込んだ証明書と署名IDが一致しません")
            profile_certs = profile.get("DeveloperCertificates") or []
            if not any(hashlib.sha1(bytes(cert)).hexdigest().upper() == fingerprint for cert in profile_certs):
                raise RuntimeError("証明書がProvisioning Profileに含まれていません。対応するProfileを選んでください")

            work = temp / "work"
            work.mkdir()
            with zipfile.ZipFile(ns.ipa) as z:
                z.extractall(work)
            app = work / app_rel
            if not app.is_dir():
                raise RuntimeError("展開したIPA内にアプリが見つかりません")
            extensions = list(app.rglob("*.appex"))
            if extensions:
                raise RuntimeError("App Extensionを含むIPAは未対応です。拡張機能ごとのProfileが必要です")
            (app / "embedded.mobileprovision").write_bytes(ns.profile.read_bytes())

            entitlements = dict(profile.get("Entitlements") or {})
            entitlements["application-identifier"] = f"{team}.{bundle}"
            entitlements["com.apple.developer.team-identifier"] = team
            entitlements_file = temp / "entitlements.plist"
            entitlements_file.write_bytes(plistlib.dumps(entitlements))

            nested = []
            for p in app.rglob("*"):
                if p.is_file() and (p.suffix == ".dylib" or p.name.endswith(".dylib")):
                    nested.append(p)
                elif p.is_dir() and p.suffix in (".framework", ".app", ".xpc"):
                    if p != app:
                        nested.append(p)
            nested.sort(key=lambda p: len(p.parts), reverse=True)
            for item in nested:
                run(["/usr/bin/codesign", "--force", "--sign", identity, "--keychain", keychain,
                     "--timestamp=none", str(item)])
            run(["/usr/bin/codesign", "--force", "--sign", identity, "--keychain", keychain,
                 "--timestamp=none", "--generate-entitlement-der", "--entitlements",
                 str(entitlements_file), str(app)])
            run(["/usr/bin/codesign", "--verify", "--deep", "--strict", "--verbose=2", str(app)], capture=True)

            output.parent.mkdir(parents=True, exist_ok=True)
            run(["/usr/bin/ditto", "-c", "-k", "--sequesterRsrc", "--keepParent",
                 str(work / "Payload"), str(output)])
            print(f"[OK] 署名済みIPAを作成しました: {output}")
            print(f"Bundle ID: {bundle}")
            print(f"Team ID: {team}")
            print(f"署名証明書: {identity_name}")
            print("注意: codesign検証成功は、Appleによる配布承認や端末でのインストール成功を保証しません。")
            return 0
        finally:
            subprocess.run(["/usr/bin/security", "delete-keychain", keychain],
                           stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except KeyboardInterrupt:
        print("\n中断しました。", file=sys.stderr)
        raise SystemExit(130)
    except Exception as exc:
        print(f"[NG] {exc}", file=sys.stderr)
        raise SystemExit(1)
