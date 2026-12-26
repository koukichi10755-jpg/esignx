#!/bin/sh
# Quiet, repeatable eSignX installer for a-Shell / a-Shell mini.
# This installs the inspection helper only; signing and installation are not performed here.

APP_DIR="$HOME/Documents/.esignx"
BIN_DIR="$HOME/Documents/bin"
TARGET="$APP_DIR/esignx.py"
TMP="$APP_DIR/esignx.py.part"
LOG="$APP_DIR/download.log"
URL="https://raw.githubusercontent.com/koukichi10755-jpg/esignx/main/esignx.py"

say() { printf '%s\n' "$*"; }
cleanup() { rm -f "$TMP" "$LOG"; }
trap cleanup EXIT HUP INT TERM

if ! command -v curl >/dev/null 2>&1 || ! command -v python3 >/dev/null 2>&1; then
  say "[NG] curl または python3 がありません。a-Shell mini の環境を確認してください。"
  exit 1
fi

if ! mkdir -p "$APP_DIR" "$BIN_DIR" 2>/dev/null; then
  say "[NG] 保存先を作成できません。Files の空き容量とアクセス権を確認してください。"
  exit 1
fi

if ! curl -fLsS --connect-timeout 10 --max-time 90 "$URL" -o "$TMP" 2>"$LOG"; then
  say "[NG] eSignXを取得できませんでした。通信状態を確認して再実行してください。"
  exit 1
fi

if ! python3 -c 'import pathlib,sys; compile(pathlib.Path(sys.argv[1]).read_text(encoding="utf-8"), sys.argv[1], "exec")' "$TMP" >/dev/null 2>&1; then
  say "[NG] ダウンロードしたファイルを確認できませんでした。保存内容は変更していません。"
  exit 1
fi

if ! mv "$TMP" "$TARGET" 2>/dev/null; then
  say "[NG] eSignXを保存できませんでした。"
  exit 1
fi

cat > "$BIN_DIR/esignx" <<'LAUNCHER'
#!/bin/sh
exec python3 "$HOME/Documents/.esignx/esignx.py" "$@"
LAUNCHER
if ! chmod 755 "$BIN_DIR/esignx" 2>/dev/null; then
  say "[NG] 起動ファイルを準備できませんでした。"
  exit 1
fi

say "[OK] eSignXをインストールしました。"
say "起動: sh \"$HOME/Documents/bin/esignx\""
say "現在の版はIPA情報の確認用です。Apple Accountのパスワードや確認コードは入力しないでください。"
