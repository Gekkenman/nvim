-- Used for the start screen (see config/start_screen.lua)
-- and to close a file without closing its window (see config/buffers.lua)
return {
	"folke/snacks.nvim",
	lazy = false,
	priority = 1000,
	opts = function()
		local start_screen = require("config.start_screen")
		return {
			dashboard = {
				width = start_screen.width,
				sections = { start_screen.sections },
			},
		}
	end,
}
