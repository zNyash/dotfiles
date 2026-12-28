local M = {}

-- Make a Lua function bind runnable from the keybindings menu (SUPER+SHIFT+/).
-- Hyprland reports such binds only as "__lua", so the menu replays them with
-- `hyprctl dispatch 'user_binds.<name>'`, which evaluates to the function.
function M.runnable(name, fn)
	user_binds = user_binds or {}
	user_binds[name] = fn
	o.bind_expressions[fn] = "user_binds." .. name
	return fn
end

function M.replace(key, description, action)
	hl.unbind(key)
	o.bind(key, description, action)
end

-- Require each module in `list` under the module prefix `prefix`
-- (e.g. load("hypr.nyash.system", { "env", "autostart" })). Used by every mod.lua.
function M.load(prefix, list)
	for _, name in ipairs(list) do
		require(prefix .. "." .. name)
	end
end

return M
