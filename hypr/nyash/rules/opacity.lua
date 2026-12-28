-- Opacity. Omarchy tags windows with a 0.985/0.96 multiplier; "override"
-- makes each value exact instead. Later rules win over earlier ones.
--   default            every window fully opaque
--   SUPER + BACKSPACE  flip the focused window (tags below)
--   SUPER + SHIFT + BACKSPACE  global mode: every window transparent
--   fullscreen         always opaque (back to its previous state on exit)
local t = require("hypr.nyash.lib.transparency")

if t.all_transparent() then
  o.window(".*", { opacity = t.level })
  o.window({ tag = t.exempt_tag }, { opacity = t.opaque })
else
  o.window(".*", { opacity = t.opaque })
  o.window({ tag = t.window_tag }, { opacity = t.level })
end

o.window({ fullscreen = true }, { opacity = t.opaque })
