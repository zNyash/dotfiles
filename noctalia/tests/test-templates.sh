#!/usr/bin/env bash
# Renders the app templates offline from a fixed palette and checks they follow
# docs/design-system.md (the same role for the same kind of area).
#   noctalia/tests/test-templates.sh
set -uo pipefail
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
repo=$(cd "$here/../.." && pwd)
templates="$repo/noctalia/templates"
fixture="$here/fixtures/tokens.json"
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
fails=0

check() { local n=$1; shift; if "$@"; then echo "ok   $n"; else echo "FAIL $n"; fails=$((fails + 1)); fi; }
has() { grep -qF -- "$2" "$1"; }
lacks() { ! grep -qF -- "$2" "$1"; }
# render <template> [dark|light]: renders with the fixture, prints the output path
# (empty file when Noctalia refuses it, e.g. an unknown role).
render() {
  local mode=${2:-dark} dest="$out/${2:-dark}-$1"
  : >"$dest"
  noctalia theme --theme-json "$fixture" --default-mode "$mode" -r "$templates/$1:$dest" >/dev/null 2>&1
  echo "$dest"
}
# role <name> [dark|light]: the fixture's hex for a role
role() { jq -r --arg m "${2:-dark}" --arg r "$1" '.[$m][$r]' "$fixture"; }

# ---------------------------------------------------------------- GTK
g4=$(render gtk4.css); g3=$(render gtk3.css)
check gtk_renders [ -s "$g4" -a -s "$g3" ]
for f in "$g4" "$g3"; do
  n=${f##*-}
  check "window_surface $n" has "$f" "@define-color window_bg_color $(role surface);"
  check "view_surface $n" has "$f" "@define-color view_bg_color $(role surface);"
  check "sidebar_low $n" has "$f" "@define-color sidebar_bg_color $(role surface_container_low);"
  check "headerbar_container $n" has "$f" "@define-color headerbar_bg_color $(role surface_container);"
  check "card_container $n" has "$f" "@define-color card_bg_color $(role surface_container);"
  check "popover_high $n" has "$f" "@define-color popover_bg_color $(role surface_container_high);"
  check "accent_primary $n" has "$f" "@define-color accent_bg_color $(role primary);"
  check "square $n" has "$f" "border-radius: 0"
  check "no_primary_selection $n" lacks "$f" ":selected { background-color: $(role primary)"
done
check gtk4_no_gtk3_mix lacks "$g4" " mix("
check gtk3_no_color_mix lacks "$g3" "color-mix("

((fails == 0)) && echo "all template checks passed"
exit $((fails > 0))
