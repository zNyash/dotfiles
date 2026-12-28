-- Window actions, focus/move/swap, and resizing.
local utils = require("hypr.nyash.lib.utils")
local M = {}
o.bind("SUPER + W", "Close window", hl.dsp.window.close())
o.bind("CTRL + ALT + DELETE", "Close all windows", "omarchy-hyprland-window-close-all")

o.bind("SUPER + T", "Toggle floating/tiling", hl.dsp.window.float({ action = "toggle" }))
o.bind("SUPER + SHIFT + T", "Toggle split", hl.dsp.layout("togglesplit"))
o.bind("SUPER + O", "Pop window out (float & pin)", "omarchy-hyprland-window-pop")
o.bind("SUPER + P", "Pin window", hl.dsp.window.pin())

-- Fill / fullscreen
o.bind("SUPER + F", "Maximize", hl.dsp.window.fullscreen({ mode = "maximized" }))
o.bind("SUPER + ALT + F", "Fullscreen", hl.dsp.window.fullscreen())
o.bind("SUPER + CTRL + F", "Tiled fullscreen", "omarchy-hyprland-window-tiled-fullscreen-toggle")

-- Focus (SUPER), move (SUPER + ALT), swap (SUPER + SHIFT), with arrows or HJKL.
local directions = {
  { keys = { "Left", "H" }, dir = "l", name = "left" },
  { keys = { "Down", "J" }, dir = "d", name = "down" },
  { keys = { "Up", "K" }, dir = "u", name = "up" },
  { keys = { "Right", "L" }, dir = "r", name = "right" },
}
for _, d in ipairs(directions) do
  for _, key in ipairs(d.keys) do
    o.bind("SUPER + " .. key, "Focus " .. d.name, hl.dsp.focus({ direction = d.dir }))
    o.bind("SUPER + ALT + " .. key, "Move window " .. d.name, hl.dsp.window.move({ direction = d.dir }))
    o.bind("SUPER + SHIFT + " .. key, "Swap window " .. d.name, hl.dsp.window.swap({ direction = d.dir }))
  end
end

-- Resize: change the split ratio. Every step is a multiple of 0.05, so an
-- exact 50/50 split (ratio 1.0) is always reachable.
local steps = {
  { mods = "SUPER + ALT + ", size = 0.05, label = " (fine)" },
  { mods = "SUPER + ", size = 0.1, label = "" },
  { mods = "SUPER + SHIFT + ", size = 0.2, label = " (big)" },
}
for _, s in ipairs(steps) do
  o.bind(s.mods .. "MINUS", "Shrink split" .. s.label, hl.dsp.layout("splitratio -" .. s.size), { repeating = true })
  o.bind(s.mods .. "EQUAL", "Grow split" .. s.label, hl.dsp.layout("splitratio +" .. s.size), { repeating = true })
end

-- Mouse
o.bind("SUPER + mouse:272", "Move window", hl.dsp.window.drag(), { mouse = true })
o.bind("SUPER + mouse:273", "Resize window", hl.dsp.window.resize(), { mouse = true })

-- Alt+Tab: focus the next (Shift: previous) window on this workspace, raised
-- so a floating one isn't left behind another. The shell's switcher overlay is
-- on SUPER+TAB (shells/<profile>/bindings.lua). Exported because a shell
-- plugin may take ALT+TAB over; that profile calls this again after it.
function M.bind_alt_tab()
  local function cycle(next)
    return function()
      hl.dispatch(hl.dsp.window.cycle_next({ next = next }))
      hl.dispatch(hl.dsp.window.bring_to_top())
    end
  end
  hl.unbind("ALT + TAB")
  hl.unbind("ALT + SHIFT + TAB")
  o.bind("ALT + TAB", "Next window", utils.runnable("next_window", cycle(true)))
  o.bind("ALT + SHIFT + TAB", "Previous window", utils.runnable("previous_window", cycle(false)))
end
M.bind_alt_tab()

return M
