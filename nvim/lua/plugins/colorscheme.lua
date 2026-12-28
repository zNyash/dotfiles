return {
  -- Colorscheme follows the desktop shell (see config/shell_colorscheme.lua)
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
