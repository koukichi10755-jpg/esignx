#!/bin/sh
# eSignX navigator UI installer for a-Shell mini.
set -eu

VERSION="0.3.0"
REPO="https://raw.githubusercontent.com/koukichi10755-jpg/esignx/main"
DOCS="$HOME/Documents"
APP_DIR="$DOCS/.esignx"
BIN_DIR="$DOCS/bin"
WORK="$DOCS/.esignx-install-$$"
PY="$APP_DIR/esignx.py"
HTML="$APP_DIR/index.html"

cleanup() { rm -rf "$WORK"; }
trap cleanup EXIT HUP INT TERM

say() { printf '%s\n' "$*"; }
fail() { say "[eSignX] $*"; exit 1; }

command -v python3 >/dev/null 2>&1 || fail "Python 3 が見つかりません。"
command -v curl >/dev/null 2>&1 || fail "curl が見つかりません。"
command -v internalbrowser >/dev/null 2>&1 || fail "a-Shell mini の internalbrowser が見つかりません。"
[ -n "${HOME:-}" ] || fail "HOME を確認できません。"
mkdir -p "$DOCS" "$APP_DIR" "$BIN_DIR" "$WORK" 2>/dev/null || fail "Documents に保存できません。"

say "eSignX $VERSION を取得しています..."
curl -fLsS --connect-timeout 15 --max-time 90 "$REPO/esignx.py" -o "$WORK/esignx.py" || fail "Python本体の取得に失敗しました。"
curl -fLsS --connect-timeout 15 --max-time 90 "$REPO/ashell/index.html" -o "$WORK/index.html" || fail "画面ファイルの取得に失敗しました。"
python3 -m py_compile "$WORK/esignx.py" >/dev/null 2>&1 || fail "Python本体の検証に失敗しました。"
grep -q "eSignX" "$WORK/index.html" || fail "画面ファイルの検証に失敗しました。"

mv "$WORK/esignx.py" "$PY"
mv "$WORK/index.html" "$HTML"

cat > "$BIN_DIR/esignx" <<'LAUNCHER'
#!/bin/sh
exec python3 "$HOME/Documents/.esignx/esignx.py" "$@"
LAUNCHER
chmod 755 "$BIN_DIR/esignx"

say "[OK] eSignX $VERSION をインストールしました。"
say "画面を開いています..."
cleanup
trap - EXIT HUP INT TERM
exec internalbrowser "file://$HTML"
