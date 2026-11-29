#!/usr/bin/env bash
# Live check (Omarchy profile): nothing is left pointing at Noctalia colors.
#   noctalia/tests/check-omarchy-colors.sh
theme="$HOME/.local/state/omarchy/current/theme"
fails=0
t() { if eval "$2"; then echo "ok   $1"; else echo "FAIL $1"; fails=1; fi; }
t kitty_uses_omarchy '[[ $(readlink -f ~/.config/kitty/current-colors.conf) == "$(readlink -f "$theme/kitty.conf")" ]]'
t btop_uses_omarchy '[[ $(readlink -f ~/.config/btop/themes/current.theme) == "$(readlink -f "$theme/btop.theme")" ]]'
t gtk_theme_catppuccin '[[ $(gsettings get org.gnome.desktop.interface gtk-theme) == *Colloid-Dark-Catppuccin* ]]'
t gtk4_link_catppuccin '[[ $(readlink -f ~/.config/gtk-4.0/gtk.css) == *Colloid-Dark-Catppuccin* ]]'
t gtk3_layers_css_unlinked '! [[ $(readlink -f ~/.config/gtk-3.0/gtk.css 2>/dev/null) == */noctalia/gtk/* ]]'
vs=$(jq -r '.name // empty' "$theme/vscode.json" 2>/dev/null)
t vscode_uses_omarchy_theme 'grep -qF "\"workbench.colorTheme\": \"$vs\"" ~/.config/Code/User/settings.json'
t hyprland_colors_module_not_loaded '! [[ $(hyprctl getoption general:col.active_border) == *"$(sed -n "s/^primary=#//p" ~/.local/state/noctalia/colors.env)"* ]]'
t luciole_back_to_builtin_palette '[[ ! -e ~/.config/luciole/colors.toml ]]'
t omarchy_shell_running 'pgrep -x quickshell >/dev/null && ! pgrep -x noctalia >/dev/null'
exit $fails
