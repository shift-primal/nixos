local border = "WinSeparator"

return {
	"OXY2DEV/markview.nvim",
	lazy = false,
	dependencies = { "saghen/blink.cmp" },
	opts = {
		preview = {
			icon_provider = "devicons",
		},
		markdown = {
			headings = { shift_width = 0 },
			-- Keep the file's own indentation, so lists line up with headings and tables
			list_items = {
				marker_minus = { add_padding = false },
				marker_plus = { add_padding = false },
				marker_star = { add_padding = false },
				marker_dot = { add_padding = false },
				marker_parenthesis = { add_padding = false },
			},
			tables = {
				-- Draw the outer borders on their own lines, not on the blank lines around the table
				use_virt_lines = true,
				hl = {
					top = { border, border, border, border },
					header = { border, border, border },
					separator = { border, border, border, border },
					row = { border, border, border },
					bottom = { border, border, border, border },
				},
			},
		},
	},
}
