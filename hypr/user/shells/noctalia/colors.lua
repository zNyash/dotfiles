-- Window border colors from Noctalia's active palette: active = primary,
-- inactive = outline. Noctalia renders noctalia/templates/hyprland-colors.lua to
-- ~/.local/state/noctalia/hyprland-colors.lua (outside the repo) and reloads
-- Hyprland. Until it has run once, Omarchy's theme borders stay.
local path = (os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")) .. "/noctalia/hyprland-colors.lua"
local ok, theme = pcall(dofile, path)
if ok and type(theme) == "table" and theme.apply_theme then
  theme.apply_theme()
end
