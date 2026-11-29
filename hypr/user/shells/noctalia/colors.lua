-- Window border colors from Noctalia's active palette. Noctalia renders its
-- Hyprland template to ~/.local/state/noctalia/hyprland-colors.lua (outside the
-- repo) and reloads Hyprland. Until it has run once, Omarchy's theme borders stay.
--   active border    primary
--   inactive border  primary, darker and desaturated (lib/color.lua muted();
--                    tune inactive_saturation / inactive_lightness there)
local path = (os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")) .. "/noctalia/hyprland-colors.lua"
local ok, theme = pcall(dofile, path)
if ok and type(theme) == "table" and theme.apply_theme then
  theme.apply_theme()
  if theme.colors and theme.colors.primary then
    hl.config({
      general = {
        col = { inactive_border = require("hypr.user.lib.color").muted(theme.colors.primary) },
      },
    })
  end
end
