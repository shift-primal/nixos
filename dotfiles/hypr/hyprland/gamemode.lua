local MOD = "SUPER"

local game_classes = {
	"^steam_app_",
	"^gamescope$",
	"^wow%.exe$",
	"^net%-runelite%-client%-runelite$",
}

-- Keys you DON'T want active while a game is focused; everything else stays active.
local disabled_in_game = {
	MOD .. " + Q",
	MOD .. " + W",
	MOD .. " + Space",
	-- add any other binds you want passed through to games
}

local function normalize_key(combo)
	local parts = {}
	for part in combo:gmatch("[^+]+") do
		parts[#parts + 1] = part:match("^%s*(.-)%s*$"):lower()
	end
	local key = table.remove(parts) or ""
	table.sort(parts)
	parts[#parts + 1] = key
	return table.concat(parts, "+")
end

local disabled_set = {}
for _, combo in ipairs(disabled_in_game) do
	disabled_set[normalize_key(combo)] = true
end

-- Record top-level binds as the rest of your config loads.
local raw_bind = hl.bind
local raw_unbind = hl.unbind
local raw_define_submap = hl.define_submap

local global_binds = {}
local in_submap = false

hl.define_submap = function(name, fn)
	return raw_define_submap(function()
		local prev = in_submap
		in_submap = true
		local ok, err = pcall(fn)
		in_submap = prev
		if not ok then
			error(err, 0)
		end
	end, name)
end

hl.bind = function(keys, action, opts)
	if not in_submap then
		global_binds[#global_binds + 1] = { keys = keys, action = action, opts = opts }
	end
	return raw_bind(keys, action, opts)
end

if raw_unbind then
	hl.unbind = function(keys, ...)
		if not in_submap then
			local norm = normalize_key(keys)
			for i = #global_binds, 1, -1 do
				if normalize_key(global_binds[i].keys) == norm then
					table.remove(global_binds, i)
				end
			end
		end
		return raw_unbind(keys, ...)
	end
end

local function is_game(w)
	if not w then
		return false
	end
	local class = (w.class or ""):lower()
	for _, pattern in ipairs(game_classes) do
		if class:find(pattern) then
			return true
		end
	end
	return w.title == "World of Warcraft"
end

local active = false

local function set_game_mode(on)
	if on == active then
		return
	end
	active = on
	hl.dispatch(hl.dsp.submap(on and "game" or "reset"))
	hl.notification.create({ text = on and "Game mode on" or "Game mode off", timeout = 1500, icon = "ok" })
end

-- Call once after all your keybinds have been registered.
local function setup()
	hl.bind = raw_bind
	hl.unbind = raw_unbind
	hl.define_submap = raw_define_submap

	hl.on("window.active", function(w)
		set_game_mode(is_game(w))
	end)

	raw_bind(MOD .. " + F12", function()
		set_game_mode(true)
	end, { description = "Game mode on (until focus changes)" })

	raw_define_submap("game", function()
		raw_bind(MOD .. " + F12", function()
			set_game_mode(false)
		end, { description = "Game mode off" })

		for _, b in ipairs(global_binds) do
			local is_universal = b.opts and b.opts.submap_universal
			if not is_universal and not disabled_set[normalize_key(b.keys)] then
				raw_bind(b.keys, b.action, b.opts)
			end
		end
	end)
end

return { setup = setup }
