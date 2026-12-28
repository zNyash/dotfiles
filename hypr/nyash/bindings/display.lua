local utils = require("hypr.nyash.lib.utils")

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

-- Gamma / brightness / contrast (wl-gammactl). The launcher keeps it to one
-- instance: pressing again focuses the open window. SHIFT quits it, which
-- resets the screen to normal.
local gamma = os.getenv("HOME") .. "/.local/bin/wl-gammactl-launch"
o.bind("SUPER + CTRL + G", "Gamma control", "uwsm-app -- " .. gamma)
o.bind("SUPER + CTRL + SHIFT + G", "Gamma control (quit and reset)", gamma .. " --quit")
