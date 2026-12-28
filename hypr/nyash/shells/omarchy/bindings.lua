-- Omarchy shell keys, same keys as the Noctalia ones

o.bind("SUPER + R", "Launcher", { menu = "root" })
o.bind("SUPER + N", "Notification center", { ipc = "notifications.showHistory" })
o.bind("SUPER + CTRL + W", "Wallpaper switcher", { menu = "background" })
o.bind("SUPER + CTRL + L", "Lock", "omarchy-system-lock")
o.bind("SUPER + ESCAPE", "Session menu", { menu = "system" })
o.bind("SUPER + PERIOD", "Emoji picker", { panel = "omarchy.emojis" })
o.bind("SUPER + CTRL + M", "Calculator", "omacalc")
o.bind("SUPER + SHIFT + SLASH", "Keybindings", "omarchy-menu-keybindings")
o.bind("SUPER + CTRL + V", "Clipboard manager", { panel = "omarchy.clipboard" })

-- Alt-Tab switcher plugin on SUPER + TAB, and ALT + TAB goes back to normal cycling
dofile(os.getenv("HOME") .. "/.config/omarchy/plugins/vbrosseau.alttab/omarchy-plugin/alttab-bindings.lua")
require("hypr.nyash.bindings.windows").bind_alt_tab()

-- Volume with the Omarchy OSD
o.bind("XF86AudioRaiseVolume", "Volume up", { audio = "raise" }, { locked = true, repeating = true })
o.bind("XF86AudioLowerVolume", "Volume down", { audio = "lower" }, { locked = true, repeating = true })
o.bind("ALT + XF86AudioRaiseVolume", "Volume up (fine)", "omarchy-audio-output-volume +1", { locked = true, repeating = true })
o.bind("ALT + XF86AudioLowerVolume", "Volume down (fine)", "omarchy-audio-output-volume -1", { locked = true, repeating = true })
o.bind("XF86AudioMute", "Mute", { audio = "mute-toggle" }, { locked = true })
o.bind("XF86AudioMicMute", "Mute microphone", "omarchy-audio-input-mute", { locked = true })

-- Media
o.bind("XF86AudioPlay", "Play/pause", { ipc = "media.playPause" }, { locked = true })
o.bind("XF86AudioPause", "Pause", { ipc = "media.playPause" }, { locked = true })
o.bind("XF86AudioNext", "Next track", { ipc = "media.next" }, { locked = true })
o.bind("XF86AudioPrev", "Previous track", { ipc = "media.previous" }, { locked = true })
