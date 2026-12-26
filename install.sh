#!/bin/sh
# eSignX installer for a-Shell / a-Shell mini.
# Installs the IPA inspection helper only; it does not sign or install apps.
set -eu

REPO="koukichi10755-jpg/esignx"
BRANCH="main"
FILE_SHA256="4f95a07782bc07d0f7022667f3a65e6f1aaad45eeb02303248f0f386fc81683c"
APP_DIR="$HOME/Documents/.esignx"
BIN_DIR="$HOME/Documents/bin"
TARGET="$APP_DIR/esignx.py"
TEMP="$APP_DIR/esignx.py.part"

say() { printf '%s\n' "$*"; }
fail() { say "[NG] $*"; exit 1; }

command -v curl >/dev/null 2>&1 || fail "curl が見つかりません。a-Shell mini で実行してください。"
command -v python3 >/dev/null 2>&1 || fail "python3 が見つかりません。a-Shell mini で実行してください。"

if command -v shasum >/dev/null 2>&1; then
  sha_file() { shasum -a 256 "$1" | awk '{print $1}'; }
elif command -v sha256sum >/dev/null 2>&1; then
  sha_file() { sha256sum "$1" | awk '{print $1}'; }
else
  fail "SHA-256確認コマンドがありません。安全のため中止します。"
fi

mkdir -p "$APP_DIR" "$BIN_DIR"
URLS="https://raw.githubusercontent.com/$REPO/$BRANCH/esignx.py
https://cdn.jsdelivr.net/gh/$REPO@$BRANCH/esignx.py"

downloaded=""
for url in $URLS; do
  rm -f "$TEMP"
  if curl -fLsS --connect-timeout 10 --max-time 90 "$url" -o "$TEMP"; then
    actual="$(sha_file "$TEMP")"
    if [ "$actual" = "$FILE_SHA256" ]; then
      downloaded="yes"
      break
    fi
    say "[注意] ダウンロード内容のSHA-256が一致しません。別の配信元を試します。"
  fi
done

[ "$downloaded" = "yes" ] || fail "eSignXの取得またはSHA-256検証に失敗しました。"
mv "$TEMP" "$TARGET"
chmod 644 "$TARGET"

cat > "$BIN_DIR/esignx" <<'LAUNCHER'
#!/bin/sh
exec python3 "$HOME/Documents/.esignx/esignx.py" "$@"
LAUNCHER
chmod 755 "$BIN_DIR/esignx"

say "[OK] eSignX をインストールしました。"
say "起動するには a-Shell mini で次を入力してください:"
say "esignx"
say ""
say "この版はIPA情報の確認用です。Apple Accountのパスワードや確認コードは入力しないでください。"
