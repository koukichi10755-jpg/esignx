#!/bin/sh
# eSignX installer for a-Shell / a-Shell mini.
set -u
VERSION=0.1.0
DOCS="$HOME/Documents"
WORK="$DOCS/.esignx-install"
APP_DIR="$DOCS/.esignx"
BIN_DIR="$DOCS/bin"
URL="https://raw.githubusercontent.com/koukichi10755-jpg/esignx/main/esignx.py"

if [ "$TERM_PROGRAM" != "a-Shell" ]; then
  echo "a-Shell / a-Shell mini で実行してください。"
  exit 1
fi
if ! mkdir -p "$WORK" "$APP_DIR" "$BIN_DIR" 2>/dev/null; then
  echo "Documents に保存できませんでした。"
  exit 1
fi
echo "eSignX $VERSION を取得しています..."
if ! curl -fsSL --connect-timeout 15 --max-time 90 "$URL" -o "$WORK/esignx.py"; then
  echo "ダウンロードできませんでした。"
  rm -rf "$WORK"
  exit 1
fi
if ! python3 -m py_compile "$WORK/esignx.py" >/dev/null 2>&1; then
  echo "取得した Python ファイルの構文確認に失敗しました。"
  rm -rf "$WORK"
  exit 1
fi
if ! mv "$WORK/esignx.py" "$APP_DIR/esignx.py"; then
  echo "保存できませんでした。"
  rm -rf "$WORK"
  exit 1
fi
printf '%s\n' '#!/bin/sh' 'exec python3 "$HOME/Documents/.esignx/esignx.py" "$@"' > "$BIN_DIR/esignx"
if ! chmod 755 "$BIN_DIR/esignx"; then
  echo "起動ファイルを設定できませんでした。"
  rm -rf "$WORK"
  exit 1
fi
rm -rf "$WORK"
echo "[OK] eSignX をインストールしました。"
echo "起動: sh \"$HOME/Documents/bin/esignx\""
echo "対応: IPA解析 / WireGuard状態の読み取り"
echo "署名・ペアリング・IPA直接インストールは未実装です。"
