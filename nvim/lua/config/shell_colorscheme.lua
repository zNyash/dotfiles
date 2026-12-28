-- Colorscheme for the active shell: Noctalia's generated one, or M.fallback on Omarchy
local M = {}

M.fallback = "catppuccin"

function M.profile()
  local path = os.getenv("SHELL_SWITCH_PROFILE_FILE") or (vim.env.HOME .. "/.config/hypr/nyash/shell")
  local f = io.open(path, "r")
  if not f then
    return "omarchy"
  end
  local word = (f:read("*a") or ""):match("^%s*(%S*)") or ""
  f:close()
  return word == "noctalia" and "noctalia" or "omarchy"
end

function M.name()
  if M.profile() == "noctalia" and #vim.api.nvim_get_runtime_file("colors/noctalia.lua", false) > 0 then
    return "noctalia"
  end
  return M.fallback
end

-- Reapply when the shell or wallpaper changes
function M.apply()
  pcall(vim.cmd.colorscheme, M.name())
end

return M
