-- Shared transparency state for rules/opacity.lua and bindings/transparency.lua.
-- Windows are opaque by default. The global mode ("all") makes every window
-- transparent; per-window tags flip a single window against the current mode.
local M = {}

M.level = "0.9 override 0.9 override" -- active, inactive opacity when transparent
M.opaque = "1.0 override 1.0 override 1.0 override"
M.window_tag = "user-transparent" -- per-window opt-in while the global mode is off
M.exempt_tag = "user-opaque" -- per-window opt-out while the global mode is on

local state_dir = (os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")) .. "/hypr"
M.state_file = state_dir .. "/transparency"

function M.all_transparent()
  local f = io.open(M.state_file, "r")
  if not f then
    return false
  end
  local value = f:read("*l")
  f:close()
  return value == "all"
end

function M.set_all_transparent(enabled)
  os.execute("mkdir -p '" .. state_dir .. "'")
  if enabled then
    local f = assert(io.open(M.state_file, "w"))
    f:write("all\n")
    f:close()
  else
    os.remove(M.state_file)
  end
end

return M
