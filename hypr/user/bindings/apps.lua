-- Applications and web apps. (SUPER + D for Discord lives in rules/discord.lua.)
o.bind("SUPER + RETURN", "Terminal", o.launch_terminal())
o.bind("SUPER + SHIFT + RETURN", "Browser", { omarchy = "browser" })

-- Luciole; SUPER + SHIFT + E opens it in the active terminal's directory.
o.bind("SUPER + E", "File manager", { launch = "luciole" })
o.bind("SUPER + SHIFT + E", "File manager (cwd)", 'uwsm-app -- luciole "$(omarchy-cmd-terminal-cwd)"')

o.bind("SUPER + C", "Code editor", { omarchy = "editor" })
o.bind("SUPER + A", "Claude", { launch = "claude-desktop", focus = "^com\\.anthropic\\.Claude$" })

-- Music: cliamp, or straight into the lofi stream.
o.bind("SUPER + M", "Music (cliamp)", "omarchy-launch-tui cliamp")
o.bind("SUPER + SHIFT + M", "Lofi (cliamp)",
  "omarchy-launch-tui cliamp 'https://www.youtube.com/watch?v=rFZHOHl-L8A' --auto-play")

-- Web apps
o.bind("SUPER + SHIFT + ALT + Y", "YouTube", { webapp = "https://youtube.com/" })
o.bind("SUPER + SHIFT + ALT + W", "WhatsApp", { webapp = "https://web.whatsapp.com/", focus = true })
o.bind("SUPER + SHIFT + ALT + T", "Twitch", { webapp = "https://www.twitch.tv/" })

-- Task monitor: btop opens instantly.
o.bind("CTRL + SHIFT + ESCAPE", "Task monitor (btop)", { tui = "btop" })
