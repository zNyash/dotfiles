return {
  -- Colorscheme follows the desktop shell profile (see config/shell_colorscheme.lua):
  -- Noctalia's wallpaper colors, or catppuccin on the Omarchy shell.
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = function()
        require("config.shell_colorscheme").apply()
      end,
    },
  },

  -- LazyVim's default theme; never shown here.
  { "folke/tokyonight.nvim", enabled = false },
}
