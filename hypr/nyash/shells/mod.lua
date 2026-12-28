-- Stuff for the active shell (switch with shell-switch)
local profile = require("hypr.nyash.lib.profile").read()
require("hypr.nyash.shells." .. profile .. ".mod")
