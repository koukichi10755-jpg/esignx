#!/bin/sh
set -eu
echo "eSignX setup check"
if ! command -v python3 >/dev/null 2>&1; then
  echo "[NG] python3 が見つかりません。a-Shell mini の環境を確認してください。"
  exit 1
fi
python3 --version
if [ ! -f "esignx.py" ]; then
  echo "[NG] esignx.py が見つかりません。リポジトリのルートで実行してください。"
  exit 1
fi
echo "[OK] 準備できました。次を実行してください:"
echo "python3 esignx.py"
