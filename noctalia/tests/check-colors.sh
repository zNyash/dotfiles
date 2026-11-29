#!/usr/bin/env bash
# Live check (Noctalia profile): templates regenerate and each app points at
# Noctalia's colors.  noctalia/tests/check-colors.sh
# (Noctalia skips rewriting unchanged files, so outputs are checked for content, not mtime.)
set -uo pipefail
fails=0
ok() { echo "ok   $1"; }
fail() { echo "FAIL $1"; fails=$((fails + 1)); }
state=${XDG_STATE_HOME:-$HOME/.local/state}/noctalia

start=$(date +%s)
sleep 1
noctalia-palette-sync; noctalia msg templates-apply >/dev/null
sleep 3

# Hyprland borders
hypr="$state/hyprland-colors.lua"
if [[ -s $hypr ]]; then ok hyprland_colors_generated; else fail hyprland_colors_generated; fi
primary=$(grep -oE 'primary = "rgb\(([0-9a-fA-F]{6})\)"' "$hypr" 2>/dev/null | grep -oE '[0-9a-fA-F]{6}' | head -1)
border=$(hyprctl getoption general:col.active_border 2>/dev/null | tr 'A-F' 'a-f')
if [[ -n $primary && $border == *"${primary,,}"* ]]; then ok hyprland_active_border_is_primary; else fail "hyprland_active_border_is_primary (primary=$primary border=$border)"; fi

# kitty
kitty_theme="$HOME/.config/kitty/themes/noctalia.conf"
if [[ -s $kitty_theme ]] && grep -q "^background" "$kitty_theme"; then ok kitty_theme_generated; else fail kitty_theme_generated; fi
if [[ $(readlink -f "$HOME/.config/kitty/current-colors.conf") == "$(readlink -f "$kitty_theme")" ]]; then ok kitty_uses_noctalia_colors; else fail kitty_uses_noctalia_colors; fi

for check in "$(dirname "$0")"/check-colors.d/*; do [[ -x $check ]] && { "$check" "$start" || fails=$((fails + 1)); }; done

((fails == 0)) && echo "all color checks passed"
exit $((fails > 0))
