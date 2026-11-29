#!/usr/bin/env bash
# Tests for bin/noctalia-palette-sync with a stub `noctalia`.
#   bin/tests/test-noctalia-palette-sync.sh
set -uo pipefail
repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
sync="$repo/bin/noctalia-palette-sync"
fails=0

setup() {
  tmp=$(mktemp -d); mkdir -p "$tmp/stubs" "$tmp/palettes"
  log="$tmp/log"; : >"$log"
  export STUB_LOG="$log" STUB_DIR="$tmp"
  export NOCTALIA_PALETTE_DIR="$tmp/palettes" NOCTALIA_APPS_TEMPLATES="$tmp/apps.toml"
  echo /walls/a.png >"$tmp/wallpaper"
  echo "custom wallpaper-layer-b" >"$tmp/scheme"
  roles='"primary":"#c8c0f3","on_primary":"#302b53","secondary":"#c9c3da","on_secondary":"#312e40","tertiary":"#efb6d7","on_tertiary":"#4a2539","error":"#ffb4ab","on_error":"#690005","surface":"#141316","on_surface":"#e5e1e5","surface_variant":"#48464e","on_surface_variant":"#c9c5cf","outline":"#938f99","shadow":"#000000","hover":"#efb6d7","on_hover":"#4a2539","terminal_background":"#141316","terminal_foreground":"#e5e1e5","terminal_cursor":"#e5e1e5","terminal_cursor_text":"#141316","terminal_selection_bg":"#48464e","terminal_selection_fg":"#e5e1e5","terminal_normal_black":"#1c1b1f","terminal_normal_red":"#f2b8b5","terminal_normal_green":"#b8f2c4","terminal_normal_yellow":"#f2e2b8","terminal_normal_blue":"#b8c7f2","terminal_normal_magenta":"#e2b8f2","terminal_normal_cyan":"#b8eef2","terminal_normal_white":"#e5e1e5","terminal_bright_black":"#48464e","terminal_bright_red":"#ffd0cd","terminal_bright_green":"#d0ffdb","terminal_bright_yellow":"#fff2d0","terminal_bright_blue":"#d0dcff","terminal_bright_magenta":"#f2d0ff","terminal_bright_cyan":"#d0fcff","terminal_bright_white":"#ffffff"'
  echo "{\"dark\":{$roles},\"light\":{${roles//#141316/#fdf8fd}}}" >"$tmp/fixture.json"
  cat >"$tmp/stubs/noctalia" <<'STUB'
#!/usr/bin/env bash
echo "noctalia $*" >>"$STUB_LOG"
case "$1 $2" in
  "msg wallpaper-get") cat "$STUB_DIR/wallpaper" ;;
  "msg color-scheme-get") cat "$STUB_DIR/scheme" 2>/dev/null ;;
  theme\ *) [[ " $* " == *" --both "* ]] && cat "$STUB_DIR/fixture.json" ;;
esac
exit 0
STUB
  chmod +x "$tmp/stubs/noctalia"
  export PATH="$tmp/stubs:$PATH"
}
teardown() { rm -rf "$tmp"; PATH=${PATH#*stubs:}; }
check() { local n=$1; shift; if "$@"; then echo "ok   $n"; else echo "FAIL $n"; cat "$log"; fails=$((fails + 1)); fi; }
# The palette written last (sync alternates wallpaper-layer-a / -b).
pal() { jq -r "$1" "$(ls -t "$tmp"/palettes/wallpaper-layer-*.json | head -1)" 2>/dev/null; }
logged() { grep -qF -- "$1" "$log"; }
not_logged() { ! grep -qF -- "$1" "$log"; }

setup
"$sync"
# Dark surfaces: layer ladder on the primary's hue (#c8c0f3 -> bin/layer-ladder).
check dark_surface_is_ladder_surface [ "$(pal .dark.mSurface)" = "#0f0e17" ]
check dark_surface_variant_is_layer2 [ "$(pal .dark.mSurfaceVariant)" = "#242231" ]
check dark_hover_is_layer3 [ "$(pal .dark.mHover)" = "#333044" ]
check dark_terminal_background_is_surface [ "$(pal .dark.terminal.background)" = "#0f0e17" ]
check light_hover_blends_over_light_surface [ "$(pal .light.mHover)" = "#fbf6fb" ]
check on_hover_is_on_surface [ "$(pal .dark.mOnHover)" = "#e5e1e5" ]
check maps_roles [ "$(pal .dark.mPrimary)" = "#c8c0f3" ]
check maps_terminal [ "$(pal .dark.terminal.normal.red)" = "#f2b8b5" ]
check has_light_variant [ "$(pal .light.mSurface)" = "#fdf8fd" ]
check generates_from_current_wallpaper logged "noctalia theme /walls/a.png --both --scheme m3-content"
check selects_palette_a_first logged "noctalia msg color-scheme-set custom wallpaper-layer-a"
check does_not_render_app_templates_itself not_logged " -c "
teardown

setup
touch "$tmp/b.png"
"$sync" "$tmp/b.png"
check uses_image_argument logged "noctalia theme $tmp/b.png --both"
teardown

setup
"$sync" DP-1
check ignores_non_file_argument logged "noctalia theme /walls/a.png --both"
teardown

setup
: >"$tmp/wallpaper"
"$sync"
check no_wallpaper_is_a_noop [ -z "$(ls "$tmp/palettes")" ]
teardown

setup
NOCTALIA_HOVER_LAYER=50 "$sync"
check light_hover_layer_strength_is_configurable [ "$(pal .light.mHover)" = "#f1edf1" ]
teardown

setup
echo "custom wallpaper-layer-a" >"$tmp/scheme"
"$sync"
check alternates_to_b_when_a_is_active logged "noctalia msg color-scheme-set custom wallpaper-layer-b"
check b_file_written [ -s "$tmp/palettes/wallpaper-layer-b.json" ]
teardown

setup
echo "custom wallpaper-layer-b" >"$tmp/scheme"
"$sync"
check alternates_back_to_a logged "noctalia msg color-scheme-set custom wallpaper-layer-a"
teardown

setup
echo "community Catppuccin Mocha Mauve-Lavender" >"$tmp/scheme"
"$sync"
check leaves_other_palette_choice_alone not_logged "color-scheme-set"
check writes_nothing_when_not_active [ -z "$(ls "$tmp/palettes")" ]
teardown

((fails == 0)) && echo "all palette-sync tests passed"
exit $((fails > 0))
