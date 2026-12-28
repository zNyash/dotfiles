local M = {}

-- Makes a Lua bind runnable from the keybindings menu (SUPER+SHIFT+/)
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

-- Loads every module in the list, used by every mod.lua
function M.load(prefix, list)
	for _, name in ipairs(list) do
		require(prefix .. "." .. name)
	end
end

return M
