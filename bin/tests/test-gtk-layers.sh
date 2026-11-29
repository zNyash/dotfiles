#!/usr/bin/env bash
# Tests for bin/layer-ladder, bin/gtk-layers-build and shell-colors.d/60-gtk
# (temp dirs, stub gsettings).
#   bin/tests/test-gtk-layers.sh
set -uo pipefail
repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
ladder="$repo/bin/layer-ladder"
build="$repo/bin/gtk-layers-build"
select="$repo/bin/shell-colors.d/60-gtk"
fails=0

setup() {
  tmp=$(mktemp -d); mkdir -p "$tmp/stubs" "$tmp/gtk-3.0" "$tmp/gtk-4.0" "$tmp/themes/Colloid-Dark-Catppuccin/gtk-4.0/assets"
  log="$tmp/log"; : >"$log"
  export STUB_LOG="$log"
  export GTK_LAYERS_COLORS="$tmp/colors.env" GTK_LAYERS_DEST="$tmp/built"
  export GTK_CONFIG_3="$tmp/gtk-3.0" GTK_CONFIG_4="$tmp/gtk-4.0" GTK_THEMES_DIR="$tmp/themes"
  cat >"$tmp/colors.env" <<'EOF'
# comment line
primary=#CBA6F7
on_primary=#1e1e2e
surface=#1e1e2e
on_surface=#cdd6f4
on_surface_variant=#a6adc8
error=#f38ba8
yellow=#f9e2af
green=#a6e3a1
EOF
  touch "$tmp/themes/Colloid-Dark-Catppuccin/gtk-4.0/gtk.css" "$tmp/themes/Colloid-Dark-Catppuccin/gtk-4.0/gtk-dark.css"
  printf '[Settings]\ngtk-theme-name=Colloid-Dark-Catppuccin\n' | tee "$tmp/gtk-3.0/settings.ini" >"$tmp/gtk-4.0/settings.ini"
  printf '#!/usr/bin/env bash\necho "gsettings $*" >>"$STUB_LOG"\n' >"$tmp/stubs/gsettings"
  chmod +x "$tmp/stubs/gsettings"
  export PATH="$tmp/stubs:$PATH"
}
teardown() { rm -rf "$tmp"; PATH=${PATH#*stubs:}; }
check() { local n=$1; shift; if "$@"; then echo "ok   $n"; else echo "FAIL $n"; fails=$((fails + 1)); fi; }
has() { grep -qF -- "$2" "$1"; }
lacks() { ! grep -qF -- "$2" "$1"; }
step() { "$ladder" "$1" | sed -n "s/^$2=//p"; }

# Ladder: design lightness offsets around the given surface (Catppuccin base #1e1e2e).
check ladder_has_seven_steps [ "$("$ladder" '#1e1e2e' | wc -l)" -eq 7 ]
check ladder_surface_is_input [ "$(step '#1E1E2E' surface)" = "#1e1e2e" ]
check ladder_layer1_catppuccin [ "$(step '#1e1e2e' layer1)" = "#27273b" ]
check ladder_layer3_catppuccin [ "$(step '#1e1e2e' layer3)" = "#42425f" ]
check ladder_grey_is_neutral [ "$(step '#808080' layer2)" = "#9b9b9b" ]
check ladder_json [ "$("$ladder" --json '#1e1e2e' | jq -r .crust)" = "#13131f" ]
"$ladder" nothex >/dev/null 2>&1; rc=$?
check ladder_rejects_bad_color [ "$rc" -eq 2 ]

setup
"$build"
g3="$tmp/built/gtk-3.0.css" g4="$tmp/built/gtk-4.0.css"
check builds_both [ -s "$g3" -a -s "$g4" ]
check window_is_surface has "$g4" "@define-color window_bg_color #1e1e2e;"
check view_is_layer1 has "$g4" "@define-color view_bg_color #27273b;"
check headerbar_is_crust has "$g4" "@define-color headerbar_bg_color #13131f;"
check sidebar_is_crust has "$g3" "@define-color sidebar_bg_color #13131f;"
check popover_is_layer2 has "$g3" "@define-color popover_bg_color #33334b;"
check accent_is_primary_lowercased has "$g4" "@define-color accent_bg_color #cba6f7;"
check accent_fg_is_on_primary has "$g4" "@define-color accent_fg_color #1e1e2e;"
check text_is_on_surface has "$g3" "@define-color window_fg_color #cdd6f4;"
check gtk4_square_corners has "$g4" "* { border-radius: 0; }"
check gtk3_square_corners has "$g3" "* { border-radius: 0; -gtk-outline-radius: 0; }"
check selected_row_is_layer3 has "$g4" "row:selected, listview > row:selected, gridview > child:selected,"
check notebook_pages_are_surface has "$g3" "notebook > stack:not(:only-child) { background-color: #1e1e2e; }"
check eto_control_probe_is_hairline has "$g3" "widget { background-color: #62628b; }"
check no_splitter_bar has "$g3" "paned > separator, paned > separator.wide {"
check no_tab_header_line has "$g4" "notebook > header { border-color: transparent; box-shadow: none; }"
check gtk3_uses_mix_not_color_mix lacks "$g3" "color-mix("
check no_leftover_tmp [ -z "$(ls -A "$tmp/built" | grep -v '^gtk-[34].0.css$')" ]
teardown

setup
sed -i '/^green=/d' "$tmp/colors.env"
"$build" 2>/dev/null; rc=$?
check build_fails_on_missing_role [ "$rc" -ne 0 -a ! -e "$tmp/built/gtk-4.0.css" ]
teardown

setup
echo "old gruvbox" >"$tmp/gtk-3.0/gtk.css"
ln -s "$tmp/themes/Colloid-Dark-Catppuccin/gtk-4.0/gtk.css" "$tmp/gtk-4.0/gtk.css"
ln -s "$tmp/themes/Colloid-Dark-Catppuccin/gtk-4.0/assets" "$tmp/gtk-4.0/assets"
ln -s "$tmp/themes/Colloid-Dark-Catppuccin/gtk-4.0/gtk-dark.css" "$tmp/gtk-4.0/gtk-dark.css"
"$build" && "$select" noctalia
check noctalia_links_gtk3 [ "$(readlink "$tmp/gtk-3.0/gtk.css")" = "$tmp/built/gtk-3.0.css" ]
check noctalia_links_gtk4 [ "$(readlink "$tmp/gtk-4.0/gtk.css")" = "$tmp/built/gtk-4.0.css" ]
check noctalia_backs_up_own_gtk3_css has "$(ls "$tmp"/gtk-3.0/gtk.css.bak.* 2>/dev/null | head -1)" "old gruvbox"
check noctalia_drops_colloid_assets [ ! -e "$tmp/gtk-4.0/assets" -a ! -e "$tmp/gtk-4.0/gtk-dark.css" ]
check noctalia_theme_adw_gtk3 has "$tmp/gtk-3.0/settings.ini" "gtk-theme-name=adw-gtk3-dark"
check noctalia_gtk4_settings_adw_gtk3 has "$tmp/gtk-4.0/settings.ini" "gtk-theme-name=adw-gtk3-dark"
check noctalia_gsettings_adw_gtk3 has "$log" "gsettings set org.gnome.desktop.interface gtk-theme adw-gtk3-dark"
"$select" omarchy
check omarchy_unlinks_gtk3 [ ! -e "$tmp/gtk-3.0/gtk.css" ]
check omarchy_keeps_backup [ -n "$(ls "$tmp"/gtk-3.0/gtk.css.bak.* 2>/dev/null)" ]
check omarchy_links_colloid_gtk4 [ "$(readlink "$tmp/gtk-4.0/gtk.css")" = "$tmp/themes/Colloid-Dark-Catppuccin/gtk-4.0/gtk.css" ]
check omarchy_links_colloid_assets [ -L "$tmp/gtk-4.0/assets" ]
check omarchy_theme_colloid has "$tmp/gtk-3.0/settings.ini" "gtk-theme-name=Colloid-Dark-Catppuccin"
teardown

setup
echo "user css" >"$tmp/gtk-3.0/gtk.css"
"$select" omarchy
check omarchy_leaves_regular_gtk3_css has "$tmp/gtk-3.0/gtk.css" "user css"
teardown

setup
"$select" noctalia
check noctalia_without_build_changes_nothing [ ! -e "$tmp/gtk-3.0/gtk.css" -a ! -s "$log" ]
teardown

((fails == 0)) && echo "all gtk-layers tests passed"
exit $((fails > 0))
