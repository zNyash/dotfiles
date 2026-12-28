-- Border colors from Noctalia's palette (active = primary, inactive = outline)
local path = (os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")) .. "/noctalia/hyprland-colors.lua"
local ok, theme = pcall(dofile, path)
if ok and type(theme) == "table" and theme.apply_theme then
  theme.apply_theme()
end
