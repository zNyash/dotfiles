hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")

-- Cursor: Omarchy's envs.lua sets XCURSOR_SIZE/HYPRCURSOR_SIZE to 24, and its
-- startup-cursor.lua restores the cursor at boot using HYPRCURSOR_SIZE (since
-- hyprcursor is enabled). Override both so the boot restore uses 18.
hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("XCURSOR_SIZE", "18")
hl.env("HYPRCURSOR_SIZE", "18")
