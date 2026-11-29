-- Shell-specific modules. The active profile ("omarchy" or "noctalia") comes
-- from ~/.config/hypr/user/shell; switch with `shell-switch`.
local profile = require("hypr.user.lib.profile").read()
require("hypr.user.shells." .. profile .. ".mod")
