-- Every Discord client goes to its own special workspace (SUPER + D)
-- silent so it doesn't pop open on autostart
local discord = "(?i).*(discord|vesktop|legcord|armcord|equibop|equicord|webcord|dorion|goofcord).*"
local DISCORD_WS = "special:discord"

hl.window_rule({
  name = "discord",
  match = { class = discord },

  workspace = DISCORD_WS .. " silent",
})

-- Web apps have a generic class, so match the title too
hl.window_rule({
  name = "discord-webapp",
  match = { initial_title = "(?i).*discord.*" },

  workspace = DISCORD_WS .. " silent",
})

-- SUPER + D: toggle the Discord workspace if it's open, otherwise open Sunbird through the bypass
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
