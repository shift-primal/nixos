hl.config({
	general = {
		gaps_in = 6,
		gaps_out = 12,

		border_size = 2,

		layout = "dwindle",
		resize_on_border = false,
	},

	decoration = {
		rounding = 8,
		rounding_power = 2,

		shadow = {
			enabled = true,
			range = 4,
			render_power = 3,
		},

		blur = {
			enabled = true,
			size = 3,
			passes = 2,
			vibrancy = 0.1696,
			noise = 0.1,
			ignore_opacity = false,
			xray = false,
		},

		wobble = {
			enabled = true,
			mesh = 16,
			stiffness = 600,
			damping = 12,
			mass = 1,
			intensity = 0.02,
			value_epsilon = 0.1,
			velocity_epsilon = 0.2,
		},
	},

	animations = {
		enabled = true,
	},

	dwindle = {
		preserve_split = true,
	},
})
