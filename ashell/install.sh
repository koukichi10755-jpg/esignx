#!/bin/sh
# eSignX installer/launcher for a-Shell and a-Shell mini.
set -eu

VERSION="0.2.0"
REPO="https://raw.githubusercontent.com/koukichi10755-jpg/esignx/main"
DOCS="$HOME/Documents"
APP_DIR="$DOCS/.esignx"
BIN_DIR="$DOCS/bin"
WORK="$DOCS/.esignx-install-$$"
PY="$APP_DIR/esignx.py"

cleanup() { rm -rf "$WORK"; }
trap cleanup EXIT HUP INT TERM

say() { printf '%s\n' "$*"; }
fail() { say "[eSignX] $*"; exit 1; }

command -v python3 >/dev/null 2>&1 || fail "Python 3 が見つかりません。a-Shell mini のPythonを有効にしてください。"
command -v curl >/dev/null 2>&1 || fail "curl が見つかりません。"
[ -n "${HOME:-}" ] || fail "HOME を確認できません。"
mkdir -p "$DOCS" "$APP_DIR" "$BIN_DIR" "$WORK" 2>/dev/null || fail "Documents に保存できません。"

say "eSignX $VERSION をダウンロードしています..."
curl -fLsS --connect-timeout 15 --max-time 90 "$REPO/esignx.py" -o "$WORK/esignx.py" || fail "ダウンロードに失敗しました。通信状態を確認してください。"
python3 -m py_compile "$WORK/esignx.py" >/dev/null 2>&1 || fail "取得したプログラムの検証に失敗しました。既存ファイルは変更していません。"
mv "$WORK/esignx.py" "$PY" || fail "アプリ本体を保存できませんでした。"

cat > "$BIN_DIR/esignx" <<'LAUNCHER'
#!/bin/sh
exec python3 "$HOME/Documents/.esignx/esignx.py" "$@"
LAUNCHER
chmod 755 "$BIN_DIR/esignx" || fail "起動ファイルを作成できませんでした。"

say "[OK] eSignX をインストールしました。"
say "起動コマンド: sh \"$BIN_DIR/esignx\""
say "機能: IPA構造・Info.plist・署名ファイルの有無の確認、WireGuard状態の読み取り"
say "未対応: Apple IDでの証明書発行、iPad上での再署名、Wireless Pairing、IPA直接インストール"
say ""
say "続けて eSignX を起動します..."
cleanup
trap - EXIT HUP INT TERM
exec python3 "$PY"
