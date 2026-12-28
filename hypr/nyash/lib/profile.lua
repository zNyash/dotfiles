-- Active shell: omarchy or noctalia, from ~/.config/hypr/nyash/shell
-- Anything else or no file means omarchy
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
