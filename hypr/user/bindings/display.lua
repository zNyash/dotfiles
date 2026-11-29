local utils = require("hypr.user.lib.utils")

utils.replace("SUPER + SHIFT + F9", "Change refresh rate to 60hz", utils.runnable("refresh_60hz", function()
  hl.monitor({ output = "DP-1", mode = "1920x1080@60", position = "0x0", scale = 1 })
end))

utils.replace("SUPER + SHIFT + F10", "Change refresh rate to 120hz", utils.runnable("refresh_120hz", function()
  hl.monitor({
    output = "DP-1",
    mode = "modeline 285.25 1920 1968 2000 2080 1080 1083 1088 1144 +hsync -vsync",
    position =
    "0x0",
    scale = 1
  })
end))

utils.replace("SUPER + SHIFT + F11", "Change refresh rate to 165hz", utils.runnable("refresh_165hz", function()
  hl.monitor({ output = "DP-1", mode = "1920x1080@165", position = "0x0", scale = 1 })
end))
