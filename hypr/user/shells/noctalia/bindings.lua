-- Noctalia keybindings: same keys as shells/omarchy/bindings.lua,
-- Noctalia backends (`noctalia msg`, see `noctalia msg --help`).
local function msg(args)
  return "noctalia msg " .. args
end

o.bind("SUPER + R", "Launcher", msg("panel-toggle launcher"))
o.bind("SUPER + N", "Notification center", msg("panel-toggle control-center notifications"))
o.bind("SUPER + CTRL + W", "Wallpaper switcher", msg("panel-toggle wallpaper"))
o.bind("SUPER + CTRL + L", "Lock", msg("session lock"))
-- Same key as Omarchy's clipboard manager (default bindings/clipboard.lua).
o.bind("SUPER + CTRL + V", "Clipboard manager", msg("panel-toggle clipboard"))
-- Searchable list of every binding, shown in Noctalia's launcher.
o.bind("SUPER + SHIFT + SLASH", "Keybindings",
  [[hyprctl binds -j | jq -r '.[] | select(.has_description) | .description' | sort -u | noctalia dmenu]])

-- Window switcher (Alt-Tab style: opens while held; Shift+Tab steps back inside it).
for _, key in ipairs({ "SUPER + TAB", "SUPER + SHIFT + TAB", "ALT + TAB", "ALT + SHIFT + TAB" }) do
  o.bind(key, key:find("SHIFT") and "Window switcher (reverse)" or "Window switcher", msg("window-switcher hold"))
end

-- Volume with the Noctalia OSD.
o.bind("XF86AudioRaiseVolume", "Volume up", msg("volume-up"), { locked = true, repeating = true })
o.bind("XF86AudioLowerVolume", "Volume down", msg("volume-down"), { locked = true, repeating = true })
o.bind("ALT + XF86AudioRaiseVolume", "Volume up (fine)", msg("volume-up 1"), { locked = true, repeating = true })
o.bind("ALT + XF86AudioLowerVolume", "Volume down (fine)", msg("volume-down 1"), { locked = true, repeating = true })
o.bind("XF86AudioMute", "Mute", msg("volume-mute"), { locked = true })
o.bind("XF86AudioMicMute", "Mute microphone", msg("mic-mute"), { locked = true })

-- Media
o.bind("XF86AudioPlay", "Play/pause", msg("media toggle"), { locked = true })
o.bind("XF86AudioPause", "Pause", msg("media pause"), { locked = true })
o.bind("XF86AudioNext", "Next track", msg("media next"), { locked = true })
o.bind("XF86AudioPrev", "Previous track", msg("media previous"), { locked = true })
