--!nonstrict
-- /rm launcher provider: uninstall an app or web app.
--
-- Noctalia hands providers only Enter, so removal is two steps:
--   Enter on an app  -> query becomes "confirm <id>" and shows Uninstall / Cancel
--   Enter on Uninstall -> omarchy-remove-launcher-entry <id> <name>
-- Package uninstalls open a terminal for sudo (Omarchy's script does that);
-- web apps, TUIs and user entries go at once.

local KIND_LABEL = {
  webapp = "Web app",
  tui = "Terminal app",
  user = "User launcher entry",
  flatpak = "Flatpak",
  app = "Package",
}

local apps = nil -- { { id, name, kind } }, nil until listed
local byId = {}
local loading = false
local lastQuery = ""
local iconCache = {}

local function iconFor(id)
  local cached = iconCache[id]
  if cached == nil then
    cached = noctalia.appIconPath(id, 48) or false
    iconCache[id] = cached
  end
  return cached or nil
end

local function appRow(app, score)
  return {
    id = "app:" .. app.id,
    title = app.name,
    subtitle = (KIND_LABEL[app.kind] or "App") .. " · Enter to uninstall",
    icon = iconFor(app.id),
    glyph = "trash",
    score = score,
  }
end

local function listRows(text)
  local filter = noctalia.string.trim(text)
  local rows = {}
  for _, app in apps do
    if filter == "" then
      table.insert(rows, appRow(app))
    else
      local score = noctalia.fuzzyScore(filter, app.name)
      if score then table.insert(rows, appRow(app, score)) end
    end
  end
  if filter == "" then
    table.sort(rows, function(a, b) return a.title:lower() < b.title:lower() end)
  else
    table.sort(rows, function(a, b) return (a.score or 0) > (b.score or 0) end)
  end
  if #rows == 0 then
    rows[1] = { id = "", title = "No matching apps", glyph = "mood-empty" }
  end
  return rows
end

local function confirmRows(id)
  local app = byId[id]
  if not app then
    return { { id = "cancel", title = "App not found", subtitle = "Enter to go back", glyph = "arrow-back" } }
  end
  local how = app.kind == "app" and "Opens a terminal to remove the package with pacman"
    or app.kind == "flatpak" and "Opens a terminal to run flatpak uninstall"
    or "Removes it right away"
  return {
    {
      id = "do:" .. id,
      title = "Uninstall " .. app.name,
      subtitle = how,
      icon = iconFor(id),
      glyph = "trash",
    },
    { id = "cancel", title = "Cancel", subtitle = "Back to the list", glyph = "arrow-back" },
  }
end

local function render(text)
  local confirmId = text:match("^%s*confirm (.+)$")
  if confirmId and apps then
    launcher.setResults(text, confirmRows(confirmId))
  elseif apps then
    launcher.setResults(text, listRows(text))
  else
    launcher.setResults(text, { { id = "", title = "Loading apps…", glyph = "loader" } })
  end
end

local function loadApps()
  if loading then return end
  loading = true
  local script = (noctalia.pluginDir() or ".") .. "/list-apps"
  noctalia.runAsync({ "bash", script }, function(res)
    loading = false
    local list, index = {}, {}
    for line in res.stdout:gmatch("[^\n]+") do
      local id, name, kind = line:match("^([^\t]+)\t([^\t]+)\t([^\t]+)$")
      if id then
        local app = { id = id, name = name, kind = kind }
        table.insert(list, app)
        index[id] = app
      end
    end
    apps, byId = list, index
    render(lastQuery)
  end, 15000)
end

function onQuery(text)
  lastQuery = text
  -- Re-list each time the provider opens at its root, so removed and newly
  -- installed apps show up without restarting the shell.
  if noctalia.string.trim(text) == "" and not loading then
    loadApps()
  elseif not apps then
    loadApps()
  end
  render(text)
end

function onActivate(id)
  if id == "" then return end

  if id == "cancel" then
    launcher.setQuery("")
    return
  end

  local appId = id:match("^app:(.+)$")
  if appId then
    launcher.setQuery("confirm " .. appId)
    return
  end

  appId = id:match("^do:(.+)$")
  local app = appId and byId[appId]
  if not app then return end

  noctalia.runAsync({ "omarchy-remove-launcher-entry", app.id, app.name }, function(res)
    if res.exitCode ~= 0 then
      local err = noctalia.string.trim(res.stderr)
      noctalia.notify("Uninstall failed", err ~= "" and err or app.name)
    elseif not res.stdout:find("terminal", 1, true) then
      noctalia.notify("Uninstalled", app.name)
    end
    apps = nil -- re-list on the next query
  end, 60000)
end
