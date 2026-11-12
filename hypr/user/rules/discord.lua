-- Every Discord client (official, Vesktop, Legcord, Equibop, WebCord, web app...)
-- goes to workspace 6. Case-insensitive match on class or title.
local discord = "(?i).*(discord|vesktop|legcord|armcord|equibop|equicord|webcord|dorion|goofcord).*"

hl.window_rule({
  name = "discord",
  match = { class = discord },

  workspace = 6,
})

-- Omarchy/Chromium web apps have a generic class, so also match the initial title.
hl.window_rule({
  name = "discord-webapp",
  match = { initial_title = "(?i).*discord.*" },

  workspace = 6,
})
