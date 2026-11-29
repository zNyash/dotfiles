local utils = require("hypr.user.lib.utils")

-- Launcher
utils.replace("SUPER + R", "Omarchy menu", "omarchy-menu toggle root")
hl.unbind("SUPER + SPACE")

-- Screenshot
utils.replace("SUPER + SHIFT + S", nil, "omarchy-capture-screenshot")

-- Emoji picker
utils.replace("SUPER + PERIOD", nil, "omarchy-shell shell toggle omarchy.emojis")

-- File explorer
-- Luciole (Noctalia's file manager). SUPER + SHIFT + E opens it in the active
-- terminal's working directory (replaces Omarchy's HEY Email web app binding).
utils.replace("SUPER + E", "File manager", { launch = "luciole" })
utils.replace("SUPER + SHIFT + E", "File manager (cwd)", 'uwsm-app -- luciole "$(omarchy-cmd-terminal-cwd)"')
-- Drop the old/duplicate Nautilus bindings.
hl.unbind("SUPER + ALT + E")
hl.unbind("SUPER + SHIFT + F")
hl.unbind("SUPER + ALT + SHIFT + F")

-- Apps and web apps (SUPER + SHIFT + ALT = web apps)
utils.replace("SUPER + A", "Claude", { launch = "claude-desktop", focus = "^com\\.anthropic\\.Claude$" }) -- was: Select all
o.bind("SUPER + SHIFT + ALT + Y", "YouTube", { webapp = "https://youtube.com/" })
o.bind("SUPER + SHIFT + ALT + W", "WhatsApp", { webapp = "https://web.whatsapp.com/", focus = true })
o.bind("SUPER + SHIFT + ALT + T", "Twitch", { webapp = "https://www.twitch.tv/" })

-- Unused Omarchy app / web app bindings
for _, key in ipairs({
  "SUPER + SHIFT + A",         -- ChatGPT
  "SUPER + SHIFT + ALT + A",   -- Grok
  "SUPER + SHIFT + C",         -- HEY Calendar
  "SUPER + SHIFT + ALT + E",   -- HEY New email
  "SUPER + SHIFT + Y",         -- YouTube (moved)
  "SUPER + SHIFT + ALT + G",   -- WhatsApp (moved)
  "SUPER + SHIFT + CTRL + G",  -- Google Messages
  "SUPER + SHIFT + X",         -- X
  "SUPER + SHIFT + ALT + X",   -- X Post
  "SUPER + SHIFT + G",         -- Signal
  "SUPER + SHIFT + O",         -- Obsidian
  "SUPER + SHIFT + W",         -- Omawrite
  "SUPER + SHIFT + SLASH",     -- 1Password
  "SUPER + SHIFT + D",         -- Docker
  "SUPER + SHIFT + CTRL + A",  -- Agent
}) do
  hl.unbind(key)
end

-- Duplicate Omarchy bindings (the other key for each still works)
hl.unbind("SUPER + CTRL + SPACE")         -- Background switcher (SUPER + CTRL + W)
hl.unbind("SUPER + SHIFT + CTRL + SPACE") -- Theme menu (SUPER + CTRL + T)
hl.unbind("SUPER + CTRL + E")             -- Emojis (SUPER + PERIOD)

-- Plugins
utils.replace("SUPER + CTRL + SHIFT + P", "Open Pomodoro Panel", "omarchy-shell shell toggle syskey8.pomodoro")

-- System
utils.replace("SUPER + ESCAPE", "System menu", "omarchy-menu toggle system")

-- Cliamp Lofi
utils.replace("SUPER + SHIFT + M", "Open music using cliamp",
  "omarchy-launch-tui cliamp 'https://www.youtube.com/watch?v=rFZHOHl-L8A' --auto-play")

-- Mission Center
utils.replace("CTRL + SHIFT + ESCAPE", "Open Mission Center (task manager)", "missioncenter")

-- Window grouping is off, so drop the rest of Omarchy's group bindings too.
-- (SUPER + ALT + 1-5 group switching is replaced in bindings/tiling.lua.)
hl.unbind("SUPER + G")
hl.unbind("SUPER + ALT + G")
hl.unbind("SUPER + ALT + TAB")
hl.unbind("SUPER + ALT + SHIFT + TAB")
hl.unbind("SUPER + CTRL + LEFT")
hl.unbind("SUPER + CTRL + RIGHT")
hl.unbind("SUPER + ALT + mouse_down")
hl.unbind("SUPER + ALT + mouse_up")
