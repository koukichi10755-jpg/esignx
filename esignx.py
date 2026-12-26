#!/usr/bin/env python3
"""eSignX: safe IPA inspection helper for a-Shell mini.

This tool does not install apps, sign/re-sign IPAs, pair devices, or alter VPN settings.
"""
from __future__ import annotations

import os
import plistlib
import shutil
import subprocess
import zipfile
from pathlib import Path

APP_TITLE = "eSignX"
VERSION = "0.1.0"


def line():
    print("-" * 44)


def pause():
    input("\nEnterで戻る...")


def analyze_ipa():
    raw = input("IPAファイルのパス: ").strip().strip('"').strip("'")
    path = Path(os.path.expanduser(raw))
    if not path.is_file():
        print("[NG] ファイルが見つかりません。Filesから共有した場所を確認してください。")
        return
    if path.suffix.lower() != ".ipa":
        print("[注意] 拡張子は .ipa ではありません。")
    try:
        with zipfile.ZipFile(path) as archive:
            names = archive.namelist()
            apps = sorted({n.split("/")[1] for n in names
                           if n.startswith("Payload/") and len(n.split("/")) > 2
                           and n.split("/")[1].endswith(".app")})
            if not apps:
                print("[NG] Payload/*.app が見つかりません。通常の iOS IPA ではない可能性があります。")
                return
            print("\n[IPA 概要]")
            print(f"ファイル: {path.name}")
            print(f"サイズ: {path.stat().st_size:,} bytes")
            print(f"アプリ数: {len(apps)}")
            for app in apps:
                prefix = f"Payload/{app}/"
                plist_name = prefix + "Info.plist"
                print(f"\nアプリ: {app}")
                if plist_name not in names:
                    print("Info.plist: 見つかりません")
                    continue
                info = plistlib.loads(archive.read(plist_name))
                print("表示名:", info.get("CFBundleDisplayName") or info.get("CFBundleName") or "不明")
                print("Bundle ID:", info.get("CFBundleIdentifier", "不明"))
                print("Version:", info.get("CFBundleShortVersionString", "不明"))
                print("Build:", info.get("CFBundleVersion", "不明"))
                print("Minimum OS:", info.get("MinimumOSVersion", "記載なし"))
                print("Supported platforms:", ", ".join(info.get("CFBundleSupportedPlatforms", [])) or "記載なし")
                executable = info.get("CFBundleExecutable")
                if executable:
                    binary = prefix + executable
                    print("実行ファイル:", "あり" if binary in names else "見つかりません")
                has_signature = any(n.startswith(prefix + "_CodeSignature/") for n in names)
                has_provision = any(n.startswith(prefix) and n.endswith("embedded.mobileprovision") for n in names)
                print("署名データ:", "あり（有効性未検証）" if has_signature else "見つかりません")
                print("埋め込みProfile:", "あり（有効性未検証）" if has_provision else "なし")
            print("\n[注意] この結果は構造の簡易確認です。署名の有効性、端末互換性、インストール可否は保証しません。")
    except zipfile.BadZipFile:
        print("[NG] ZIP/IPAとして読み取れません。")
    except Exception as exc:
        print(f"[ERROR] 解析できませんでした: {type(exc).__name__}: {exc}")


def wireguard_status():
    line()
    print("WireGuard 状態確認（読み取りのみ）")
    wg = shutil.which("wg")
    if not wg:
        print("この a-Shell mini 環境では wg コマンドを確認できませんでした。")
        print("WireGuard アプリを開き、トンネルの接続状態を確認してください。")
        return
    try:
        result = subprocess.run([wg, "show"], capture_output=True, text=True, timeout=5)
        if result.returncode == 0 and result.stdout.strip():
            print(result.stdout)
        elif result.returncode == 0:
            print("wg は実行できましたが、表示できるインターフェースはありません。")
        else:
            print("状態を取得できません。WireGuard アプリ側で確認してください。")
    except Exception as exc:
        print("状態確認に失敗:", type(exc).__name__)


def pairing_help():
    line()
    print("Wireless Pairing")
    print("eSignX / a-Shell mini から Apple のペアリング処理を直接実行することはできません。")
    print("iPadOS の設定と、Apple が提供する対応手段を使用してください。")
    print("このツールはペアリング情報の読み取り・生成・保護回避を行いません。")


def install_help():
    line()
    print("IPA インストール")
    print("このツールは IPA を直接インストールしません。")
    print("署名済みで、利用資格・有効期限・端末互換性を満たす IPA を、")
    print("対応する正規のサイドロードアプリ等からインストールしてください。")
    print("インストール後はホーム画面でアプリを開き、動作を確認してください。")


def main():
    while True:
        line()
        print(f"{APP_TITLE} v{VERSION}  |  iPad / a-Shell mini")
        line()
        print("1. IPAファイルを解析")
        print("2. WireGuard 状態確認")
        print("3. Wireless Pairing の案内")
        print("4. IPAインストールの案内")
        print("5. 終了")
        choice = input("\n番号: ").strip()
        if choice == "1":
            analyze_ipa()
            pause()
        elif choice == "2":
            wireguard_status()
            pause()
        elif choice == "3":
            pairing_help()
            pause()
        elif choice == "4":
            install_help()
            pause()
        elif choice == "5":
            print("eSignX を終了します。")
            break
        else:
            print("1〜5を入力してください。")


if __name__ == "__main__":
    main()
