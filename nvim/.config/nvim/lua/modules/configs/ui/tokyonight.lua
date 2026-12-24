return function()
	local transparent_background = require("core.settings").transparent_background

	require("modules.utils").load_plugin("tokyonight", {
		style = "night",
		transparent = transparent_background,
		terminal_colors = true,
		on_highlights = function(hl, colors)
			hl.NotifyBackground = { bg = colors.bg_dark }
		end,
		styles = {
			sidebars = transparent_background and "transparent" or "dark",
			floats = transparent_background and "transparent" or "dark",
		},
	})
end
