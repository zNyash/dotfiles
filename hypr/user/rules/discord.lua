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

-- SUPER + D:
--   Discord window open        -> toggle the Discord workspace
--   running, closed to tray    -> relaunch plain `discord`; Chromium's singleton
--                                 hands off to the running (bypassed) instance and
--                                 its window comes back, no second copy starts
--   not running                -> start it through the GoLiveBypass tunnel
-- The bypass helper deletes Discord's singleton lock, so it must only run when
-- no Discord process exists; the check is on the process, not on windows.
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

local function discord_process_running()
  local pipe = io.popen("pgrep -x Discord >/dev/null && echo yes")
  if not pipe then
    return false
  end
  local out = pipe:read("*a") or ""
  pipe:close()
  return out:find("yes", 1, true) ~= nil
end

hl.unbind("SUPER + D")
o.bind("SUPER + D", "Discord (bypass) / toggle Discord workspace", require("hypr.user.lib.utils").runnable("discord", function()
  if not discord_window_open() then
    if discord_process_running() then
      hl.exec_cmd("discord")
    else
      hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/discord-bypass")
    end
  end
  hl.dispatch(hl.dsp.workspace.toggle_special("discord"))
end))
