local M = {}

function M.replace(key, description, action)
	hl.unbind(key)
	o.bind(key, description, action)
end

-- Require each module in `list` under the module prefix `prefix`
-- (e.g. load("hypr.user.system", { "env", "autostart" })). Used by every mod.lua.
function M.load(prefix, list)
	for _, name in ipairs(list) do
		require(prefix .. "." .. name)
	end
end

return M
