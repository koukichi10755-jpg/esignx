#!/bin/sh
# eSignX installer for a-Shell / a-Shell mini.
# Run in a-Shell: curl -fsSL https://raw.githubusercontent.com/koukichi10755-jpg/esignx/main/ashell/install.sh | sh

SHA256=4f95a07782bc07d0f7022667f3a65e6f1aaad45eeb02303248f0f386fc81683c
VERSION=0.1.0
DOCS="$HOME/Documents"
WORK="$DOCS/.esignx-install"
APP_DIR="$DOCS/.esignx"
BIN_DIR="$DOCS/bin"
URL="https://raw.githubusercontent.com/koukichi10755-jpg/esignx/main/esignx.py"
installed=0

if [ "$TERM_PROGRAM" != "a-Shell" ]; then
  echo "eSignX は a-Shell / a-Shell mini で実行してください。"
  echo "curl -fsSL https://raw.githubusercontent.com/koukichi10755-jpg/esignx/main/ashell/install.sh | sh"
else
  rm -rf "$WORK"
  if mkdir -p "$WORK" "$APP_DIR" "$BIN_DIR" 2>/dev/null; then
    printf '%s\n' \
      'import hashlib, os, sys' \
      'src, target, expected = sys.argv[1:4]' \
      'try:' \
      '    data = open(src, "rb").read()' \
      '    actual = hashlib.sha256(data).hexdigest()' \
      '    if actual != expected:' \
      '        print("取得したファイルの検証に失敗しました。")' \
      '    else:' \
      '        tmp = target + ".new"' \
      '        with open(tmp, "wb") as f: f.write(data)' \
      '        os.replace(tmp, target)' \
      '        print("SOURCE_OK")' \
      'except Exception as e:' \
      '    print("インストールを完了できませんでした:", type(e).__name__)' \
      > "$WORK/check.py"

    echo "eSignX $VERSION を取得しています..."
    if curl -fsSL --connect-timeout 15 --max-time 90 "$URL" -o "$WORK/esignx.py" 2>/dev/null; then
      python3 "$WORK/check.py" "$WORK/esignx.py" "$APP_DIR/esignx.py" "$SHA256" > "$WORK/result.txt" 2>/dev/null
      if grep -q "SOURCE_OK" "$WORK/result.txt"; then
        printf '%s\n' '#!/bin/sh' 'exec python3 "$HOME/Documents/.esignx/esignx.py" "$@"' > "$BIN_DIR/esignx"
        if chmod 755 "$BIN_DIR/esignx" 2>/dev/null; then
          installed=1
          echo "[OK] eSignX をインストールしました。"
          echo "起動: sh \"$HOME/Documents/bin/esignx\""
          echo "IPA解析とWireGuard状態の読み取りに対応しています。"
          echo "署名・再署名・IPA直接インストールは行いません。"
        fi
      else
        echo "[NG] ダウンロード内容を確認できませんでした。既存ファイルは置き換えていません。"
      fi
    else
      echo "[NG] ダウンロードできませんでした。通信状態を確認して再実行してください。"
    fi
    rm -rf "$WORK"
  else
    echo "[NG] Documents に保存できませんでした。"
  fi
fi
