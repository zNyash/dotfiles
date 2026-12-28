hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")

-- Cursor size 18 (Omarchy sets 24 and uses it at boot too)
hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("XCURSOR_SIZE", "18")
hl.env("HYPRCURSOR_SIZE", "18")

-- ~/.local/bin first so my omarchy-launch-shell wins over Omarchy's
do
  local local_bin = os.getenv("HOME") .. "/.local/bin"
  local kept = { local_bin }
  for entry in (os.getenv("PATH") or ""):gmatch("[^:]+") do
    if entry ~= local_bin then table.insert(kept, entry) end
  end
  hl.env("PATH", table.concat(kept, ":"))
end
