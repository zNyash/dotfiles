-- Transparency toggles (rules live in rules/opacity.lua, state in
-- lib/transparency.lua). Works the same under every shell profile.
local t = require("hypr.nyash.lib.transparency")
local utils = require("hypr.nyash.lib.utils")
local M = {}

-- Flip the focused window against the current mode.
function M.toggle_window()
  local tag = t.all_transparent() and t.exempt_tag or t.window_tag
  hl.dispatch(hl.dsp.window.tag({ tag = tag }))
end

-- Flip the global mode; the reload re-reads it in rules/opacity.lua.
function M.toggle_all()
  t.set_all_transparent(not t.all_transparent())
  hl.exec_cmd("hyprctl reload")
end

o.bind("SUPER + BACKSPACE", "Transparency (window)", utils.runnable("transparency_window", M.toggle_window))
o.bind("SUPER + SHIFT + BACKSPACE", "Transparency (all windows)", utils.runnable("transparency_all", M.toggle_all))

return M
