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
# GTK 3's mix() anywhere in GTK 4 (also inside image(mix(...))) breaks the sheet.
check gtk4_no_gtk3_mix bash -c "! grep -qE '(^|[^-a-z])mix\\(' '$g4'"
check mix_check_sees_nested_mix grep -qE '(^|[^-a-z])mix\(' "$g3"
check gtk3_no_color_mix lacks "$g3" "color-mix("
# OpenTabletDriver draws its tablet bounds in the view color on a notebook
# page: the page must differ from the view or the bounds vanish.
check gtk3_notebook_page_low has "$g3" "notebook > stack:not(:only-child) { background-color: $(role surface_container_low); }"
# GTK 3 splitters (OpenTabletDriver's panes): no bar, the panes' shades separate them.
check gtk3_no_splitter_bar has "$g3" "paned > separator, paned > separator.wide {"
check gtk3_eto_line_probe has "$g3" "widget { background-color: $(role outline_variant); }"
# Only the gtk4 template's post_hook links GTK (it renders last; hooks run
# right after their own template), not the colors hook that renders first.
check colors_hook_does_not_link_gtk lacks "$repo/bin/noctalia-colors-hook" "60-gtk"

# ---------------------------------------------------------------- VS Code, Neovim
v=$(render vscode-theme.json); n=$(render nvim-colors.lua)
vs() { jq -r --arg k "$1" '.colors[$k]' "$v"; }
check vscode_renders [ -s "$v" ]
check vscode_sidebar_low [ "$(vs sideBar.background)" = "$(role surface_container_low)" ]
check vscode_tabbar_container [ "$(vs editorGroupHeader.tabsBackground)" = "$(role surface_container)" ]
check vscode_statusbar_container [ "$(vs statusBar.background)" = "$(role surface_container)" ]
check vscode_widget_high [ "$(vs editorWidget.background)" = "$(role surface_container_high)" ]
check vscode_titlebar_container [ "$(vs titleBar.activeBackground)" = "$(role surface_container)" ]
check vscode_list_selection_neutral [ "$(vs list.activeSelectionBackground)" = "$(role surface_container_highest)" ]
check vscode_editor_selection_neutral [ "$(vs editor.selectionBackground)" = "$(role surface_container_highest)" ]
check nvim_renders [ -s "$n" ]
check nvim_high_is_container_high has "$n" "bg_high = \"$(role surface_container_high)\""
check nvim_float_high has "$n" 'hl("NormalFloat", { fg = c.fg, bg = c.bg_high })'
check nvim_menu_high has "$n" 'hl("Pmenu", { fg = c.fg, bg = c.bg_high })'
check nvim_visual_neutral has "$n" 'hl("Visual", { bg = c.bg_highest })'
check nvim_no_primary_box lacks "$n" "primary_box"

# A role Noctalia doesn't emit: it writes nothing, so GTK would keep old colors.
printf 'x {{colors.no_such_role.default.hex}}\n' >"$out/bad.css"
: >"$out/bad.out"
noctalia theme --theme-json "$fixture" -r "$out/bad.css:$out/bad.out" >/dev/null 2>&1
check unknown_role_writes_nothing [ ! -s "$out/bad.out" ]
check templates_use_known_roles_only [ -z "$(grep -ohE '\{\{ *colors\.[a-z_]+' "$templates"/gtk[34].css | sed -E 's/.*colors\.//' | sort -u | while read -r r; do [[ $(role "$r") == "null" ]] && echo "$r"; done)" ]

# ---------------------------------------------------------------- 60-gtk linking
# (stub gsettings, temp GTK dirs; the built files are the rendered templates)
select="$repo/bin/shell-colors.d/60-gtk"
setup() {
  tmp=$(mktemp -d); mkdir -p "$tmp/stubs" "$tmp/gtk-3.0" "$tmp/gtk-4.0" "$tmp/built" "$tmp/themes/Colloid-Dark-Catppuccin/gtk-4.0/assets"
  log="$tmp/log"; : >"$log"
  export STUB_LOG="$log" GTK_LAYERS_DEST="$tmp/built"
  export GTK_CONFIG_3="$tmp/gtk-3.0" GTK_CONFIG_4="$tmp/gtk-4.0" GTK_THEMES_DIR="$tmp/themes"
  cp "$g3" "$tmp/built/gtk-3.0.css"; cp "$g4" "$tmp/built/gtk-4.0.css"
  touch "$tmp/themes/Colloid-Dark-Catppuccin/gtk-4.0/gtk.css" "$tmp/themes/Colloid-Dark-Catppuccin/gtk-4.0/gtk-dark.css"
  printf '[Settings]\ngtk-theme-name=Colloid-Dark-Catppuccin\n' | tee "$tmp/gtk-3.0/settings.ini" >"$tmp/gtk-4.0/settings.ini"
  printf '#!/usr/bin/env bash\necho "gsettings $*" >>"$STUB_LOG"\n' >"$tmp/stubs/gsettings"
  chmod +x "$tmp/stubs/gsettings"
  oldpath=$PATH; export PATH="$tmp/stubs:$PATH"
}
teardown() { rm -rf "$tmp"; PATH=$oldpath; }

setup
echo "old gruvbox" >"$tmp/gtk-3.0/gtk.css"
ln -s "$tmp/themes/Colloid-Dark-Catppuccin/gtk-4.0/gtk.css" "$tmp/gtk-4.0/gtk.css"
ln -s "$tmp/themes/Colloid-Dark-Catppuccin/gtk-4.0/assets" "$tmp/gtk-4.0/assets"
ln -s "$tmp/themes/Colloid-Dark-Catppuccin/gtk-4.0/gtk-dark.css" "$tmp/gtk-4.0/gtk-dark.css"
"$select" noctalia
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
rm "$tmp/built/gtk-3.0.css"
"$select" noctalia
check noctalia_without_output_changes_nothing [ ! -e "$tmp/gtk-3.0/gtk.css" -a ! -s "$log" ]
teardown

((fails == 0)) && echo "all template checks passed"
exit $((fails > 0))
