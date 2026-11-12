-- Force full opacity on every window.
-- Omarchy tags every window with "default-opacity" and applies a 0.985/0.96
-- opacity multiplier. Opacity rules multiply by default, so a plain "1 1"
-- rule does nothing. "override" makes each value exact instead.
o.window(".*", { opacity = "1.0 override 1.0 override 1.0 override" })
