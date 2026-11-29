-- Learn how to configure Hyprland: https://wiki.hypr.land/Configuring/Start/

-- Omarchy's bootstrap keeps path setup out of this user config.
dofile((os.getenv("OMARCHY_PATH") or "/usr/share/omarchy") .. "/default/hypr/bootstrap.lua")

-- Disable all Omarchy default bindings, or only those for preinstalled apps:
-- omarchy_default_bindings = false
-- omarchy_preinstalled_bindings = false

-- Load Omarchy defaults.
require("default.hypr.omarchy")

-- Personal config. Enable/disable modules in user/entry.lua.
-- Uses the "hypr." prefix so it resolves to ~/.config/hypr/ and is reloaded
-- by Omarchy's bootstrap on every config reload.
require("hypr.bindings")
require("hypr.user.entry")

-- Toggle config flags dynamically.
require("default.hypr.toggles")
