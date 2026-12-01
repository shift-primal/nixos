local MOD = "SUPER"

local game_classes = {
	"^steam_app_",
	"^gamescope$",
	"^wow%.exe$",
	"^net%-runelite%-client%-runelite$",
}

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

hl.on("window.active", function(w)
	set_game_mode(is_game(w))
end)

hl.bind(MOD .. " + F12", function()
	set_game_mode(true)
end, { description = "Game mode on (until focus changes)" })

-- Only these keys work while a game is focused; everything else goes to the game.
hl.define_submap("game", function()
	hl.bind(MOD .. " + F12", function()
		set_game_mode(false)
	end, { description = "Game mode off" })

	hl.bind("ALT + Tab", hl.dsp.window.cycle_next(), { description = "Cycle focus forward" })

	for i = 1, 5 do
		hl.bind(MOD .. " + " .. i, hl.dsp.focus({ workspace = i }), { description = "Go to workspace " .. i })
	end

	for key, cmd in pairs({
		XF86AudioRaiseVolume = "volume-up",
		XF86AudioLowerVolume = "volume-down",
		XF86AudioMute = "volume-mute",
	}) do
		hl.bind(key, hl.dsp.exec_cmd("noctalia msg " .. cmd), { repeating = true, locked = true })
	end
end)
