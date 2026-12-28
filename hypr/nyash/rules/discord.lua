-- Every Discord client (official, Vesktop, Legcord, Equibop, WebCord, web app...)
-- lives on its own special workspace, toggled with SUPER + D.
-- Case-insensitive match on class or title. "silent" keeps Discord from
-- popping the workspace open when it starts (e.g. at autostart).
local discord = "(?i).*(discord|vesktop|legcord|armcord|equibop|equicord|webcord|dorion|goofcord).*"
local DISCORD_WS = "special:discord"

hl.window_rule({
  name = "discord",
  match = { class = discord },

  workspace = DISCORD_WS .. " silent",
})

-- Omarchy/Chromium web apps have a generic class, so also match the initial title.
hl.window_rule({
  name = "discord-webapp",
  match = { initial_title = "(?i).*discord.*" },

  workspace = DISCORD_WS .. " silent",
})

-- SUPER + D (Sunbird / Discord Phoenix):
--   Discord window open  -> toggle the Discord workspace
--   otherwise            -> launch Sunbird through the GoLiveBypass tunnel
-- Phoenix (class com.discord.libdiscord) matches the rule above. When it is
-- closed to the tray, launching again inside the same discord-vpn netns is
-- meant to hand off to the running instance (its local port lives there).
local discord_names = { "discord", "vesktop", "legcord", "armcord", "equibop", "equicord", "webcord", "dorion", "goofcord" }

local function discord_window_open()
  for _, window in ipairs(hl.get_windows()) do
    local text = ((window.class or "") .. " " .. (window.initial_title or "")):lower()
    for _, name in ipairs(discord_names) do
      if text:find(name, 1, true) then
        return true
      end
    end
  end
  return false
end

hl.unbind("SUPER + D")
o.bind("SUPER + D", "Sunbird (bypass) / toggle Discord workspace", require("hypr.nyash.lib.utils").runnable("discord", function()
  if not discord_window_open() then
    hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/sunbird-bypass")
  end
  hl.dispatch(hl.dsp.workspace.toggle_special("discord"))
end))
