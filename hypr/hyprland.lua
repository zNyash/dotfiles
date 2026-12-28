-- Learn how to configure Hyprland: https://wiki.hypr.land/Configuring/Start/

-- Omarchy's bootstrap keeps path setup out of this user config.
dofile((os.getenv("OMARCHY_PATH") or "/usr/share/omarchy") .. "/default/hypr/bootstrap.lua")

-- Omarchy's default binds are off, all my keys are in nyash/
omarchy_default_bindings = false

-- Load Omarchy defaults.
require("default.hypr.omarchy")

-- My config, turn modules on and off in nyash/entry.lua
require("hypr.nyash.entry")

-- Toggle config flags dynamically.
require("default.hypr.toggles")

-- HyprMod managed settings
require("hyprland-gui")
