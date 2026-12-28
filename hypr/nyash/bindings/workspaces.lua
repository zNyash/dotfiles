-- Workspaces: SUPER + number switches, SUPER + ALT moves the window there
-- SUPER + SHIFT + ALT moves it without following, SUPER + scroll cycles
for workspace = 1, 10 do
  local key = tostring(workspace % 10)
  local ws = tostring(workspace)
  o.bind("SUPER + " .. key, "Switch to workspace " .. ws, hl.dsp.focus({ workspace = ws }))
  o.bind("SUPER + ALT + " .. key, "Move window to workspace " .. ws, hl.dsp.window.move({ workspace = ws }))
  o.bind("SUPER + SHIFT + ALT + " .. key, "Move window silently to workspace " .. ws,
    hl.dsp.window.move({ workspace = ws, follow = false }))
end

o.bind("SUPER + mouse_down", "Next workspace", hl.dsp.focus({ workspace = "e+1" }))
o.bind("SUPER + mouse_up", "Previous workspace", hl.dsp.focus({ workspace = "e-1" }))
