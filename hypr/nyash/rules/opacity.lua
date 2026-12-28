-- Opacity
--   SUPER + BACKSPACE          flip the focused window
--   SUPER + SHIFT + BACKSPACE  everything transparent
--   fullscreen is always opaque
local t = require("hypr.nyash.lib.transparency")

if t.all_transparent() then
  o.window(".*", { opacity = t.level })
  o.window({ tag = t.exempt_tag }, { opacity = t.opaque })
else
  o.window(".*", { opacity = t.opaque })
  o.window({ tag = t.window_tag }, { opacity = t.level })
end

o.window({ fullscreen = true }, { opacity = t.opaque })
