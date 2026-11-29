-- Window border colors from the current wallpaper. Noctalia renders its
-- Hyprland template to ~/.local/state/noctalia/hyprland-colors.lua (outside the
-- repo, it changes with every wallpaper) and reloads Hyprland. Until it has
-- run once, Omarchy's theme borders stay.
local path = (os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")) .. "/noctalia/hyprland-colors.lua"
local ok, theme = pcall(dofile, path)
if ok and type(theme) == "table" and theme.apply_theme then
  theme.apply_theme()
end
