#!/usr/bin/env bash
# Neovim picks its colorscheme from the shell profile.
#   noctalia/tests/test-nvim-colorscheme.sh
fails=0
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
name_for() { # profile -> colors_name reported by headless nvim
  echo "$1" >"$tmp/shell"
  SHELL_SWITCH_PROFILE_FILE="$tmp/shell" timeout 60 nvim --headless \
    -c 'autocmd User VeryLazy lua io.write(vim.g.colors_name or "none") vim.cmd("qa!")' \
    -c 'lua vim.defer_fn(function() io.write(vim.g.colors_name or "none") vim.cmd("qa!") end, 3000)' 2>/dev/null | head -c 40
}
got=$(name_for noctalia)
[[ $got == noctalia* ]] && echo "ok   noctalia_profile_uses_noctalia" || { echo "FAIL noctalia_profile_uses_noctalia (got '$got')"; fails=1; }
got=$(name_for omarchy)
[[ $got == catppuccin* ]] && echo "ok   omarchy_profile_uses_catppuccin" || { echo "FAIL omarchy_profile_uses_catppuccin (got '$got')"; fails=1; }
f="${XDG_DATA_HOME:-$HOME/.local/share}/nvim/site/colors/noctalia.lua"
grep -q 'vim.g.colors_name = "noctalia"' "$f" 2>/dev/null && echo "ok   noctalia_colorscheme_generated" || { echo "FAIL noctalia_colorscheme_generated"; fails=1; }
exit $fails
