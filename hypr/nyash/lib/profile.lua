-- Active desktop shell profile: "omarchy" or "noctalia".
-- Stored as one word in ~/.config/hypr/nyash/shell (also read by
-- ~/.local/bin/omarchy-launch-shell and shell-switch). Anything else,
-- including a missing or empty file, means "omarchy".
local M = {}

M.default_path = os.getenv("HOME") .. "/.config/hypr/nyash/shell"
M.valid = { omarchy = true, noctalia = true }

function M.read(path)
  local f = io.open(path or M.default_path, "r")
  if not f then
    return "omarchy"
  end
  local word = (f:read("*a") or ""):match("^%s*(%S*)%s*$") or ""
  f:close()
  return M.valid[word] and word or "omarchy"
end

return M
