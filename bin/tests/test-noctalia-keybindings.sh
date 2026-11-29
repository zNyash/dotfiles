#!/usr/bin/env bash
# Tests for bin/noctalia-keybindings: Omarchy's keybindings menu shown in
# Noctalia's launcher, with stubs for `noctalia` and `omarchy-menu-keybindings`.
#   bin/tests/test-noctalia-keybindings.sh
set -uo pipefail
repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
menu="$repo/bin/noctalia-keybindings"
fails=0

setup() {
  tmp=$(mktemp -d); mkdir -p "$tmp/stubs"
  log="$tmp/log"; : >"$log"
  export STUB_LOG="$log" STUB_DIR="$tmp"
  # Omarchy's menu: pipes its rows into omarchy-menu-select and logs which row
  # it would run, exactly as the real script matches it ($1 == selection).
  cat >"$tmp/stubs/omarchy-menu-keybindings" <<'STUB'
#!/usr/bin/env bash
rows=$'SUPER + RETURN                      → Terminal\nSUPER + ESCAPE                      → Session menu'
selection=$(printf '%s\n' "$rows" | omarchy-menu-select "Keybindings" -- --width 800 --height 500)
while IFS= read -r row; do
  [[ $row == "$selection" ]] && echo "run: $row" >>"$STUB_LOG"
done <<<"$rows"
exit 0
STUB
  # Noctalia's dmenu: logs its args and items, answers with $STUB_DIR/pick.
  cat >"$tmp/stubs/noctalia" <<'STUB'
#!/usr/bin/env bash
echo "noctalia $*" >>"$STUB_LOG"
cat >>"$STUB_LOG"
cat "$STUB_DIR/pick" 2>/dev/null
exit 0
STUB
  chmod +x "$tmp/stubs/"*
  export PATH="$tmp/stubs:$PATH"
}
teardown() { rm -rf "$tmp"; PATH=${PATH#*stubs:}; }
check() { local n=$1; shift; if "$@"; then echo "ok   $n"; else echo "FAIL $n"; cat "$log"; fails=$((fails + 1)); fi; }
logged() { grep -qF -- "$1" "$log"; }
not_logged() { ! grep -qF -- "run:" "$log"; }

setup
printf 'SUPER + ESCAPE                      → Session menu\n' >"$tmp/pick"
"$menu"
check "rows are shown in noctalia dmenu with the prompt" logged "noctalia dmenu -p Keybindings"
check "row list reaches the launcher" logged "→ Terminal"
check "picked row runs its binding" logged "run: SUPER + ESCAPE                      → Session menu"
teardown

setup
# The launcher may hand the row back with its padding collapsed or trimmed.
printf 'SUPER + RETURN → Terminal  \n' >"$tmp/pick"
"$menu"
check "row with collapsed spacing still runs" logged "run: SUPER + RETURN                      → Terminal"
teardown

setup
: >"$tmp/pick"
"$menu"
check "dismissed launcher runs nothing" not_logged
teardown

setup
printf 'something typed\n' >"$tmp/pick"
"$menu"
check "text matching no row runs nothing" not_logged
teardown

((fails == 0)) && echo "all passed" || { echo "$fails failed"; exit 1; }
