return {
  -- add gruvbox
  { "ellisonleao/gruvbox.nvim" },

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
}
