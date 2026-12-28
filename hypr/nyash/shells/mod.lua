-- Shell-specific modules. The active profile ("omarchy" or "noctalia") comes
-- from ~/.config/hypr/nyash/shell; switch with `shell-switch`.
local profile = require("hypr.nyash.lib.profile").read()
require("hypr.nyash.shells." .. profile .. ".mod")
