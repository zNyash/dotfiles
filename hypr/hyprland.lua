-- Learn how to configure Hyprland: https://wiki.hypr.land/Configuring/Start/

-- Omarchy's bootstrap keeps path setup out of this user config.
dofile((os.getenv("OMARCHY_PATH") or "/usr/share/omarchy") .. "/default/hypr/bootstrap.lua")

-- Omarchy default bindings are off: every key is defined in nyash/ (see
-- nyash/bindings/mod.lua for the keybinding guideline).
omarchy_default_bindings = false

-- Load Omarchy defaults.
require("default.hypr.omarchy")

-- Personal config. Enable/disable modules in nyash/entry.lua.
-- Uses the "hypr." prefix so it resolves to ~/.config/hypr/ and is reloaded
-- by Omarchy's bootstrap on every config reload.
require("hypr.nyash.entry")

-- Toggle config flags dynamically.
require("default.hypr.toggles")

-- HyprMod managed settings
require("hyprland-gui")
