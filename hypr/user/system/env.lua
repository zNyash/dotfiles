hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")

-- Cursor: Omarchy's envs.lua sets XCURSOR_SIZE/HYPRCURSOR_SIZE to 24, and its
-- startup-cursor.lua restores the cursor at boot using HYPRCURSOR_SIZE (since
-- hyprcursor is enabled). Override both so the boot restore uses 18.
hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("XCURSOR_SIZE", "18")
hl.env("HYPRCURSOR_SIZE", "18")

-- ~/.local/bin first, ahead of /usr/share/omarchy/bin (which Omarchy's
-- envs.lua puts first), so ~/.local/bin/omarchy-launch-shell can pick the
-- shell for the active profile.
do
  local local_bin = os.getenv("HOME") .. "/.local/bin"
  local kept = { local_bin }
  for entry in (os.getenv("PATH") or ""):gmatch("[^:]+") do
    if entry ~= local_bin then table.insert(kept, entry) end
  end
  hl.env("PATH", table.concat(kept, ":"))
end
