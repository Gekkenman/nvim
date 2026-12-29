-- Browse and change folders as if they are text. Open it on the left with "-"
local function sidebar(name, ...)
	local args = { ... }
	return function()
		require("config.sidebar")[name](unpack(args))
	end
end

return {
	"stevearc/oil.nvim",
	lazy = false, -- so "nvim some-folder" opens in oil too
	dependencies = { "echasnovski/mini.icons" },
	opts = {
		delete_to_trash = true,
		watch_for_changes = true, -- show changes made outside nvim
		keymaps = {
			-- the other keys are oil's defaults, press g? in a folder to see them all
			["<C-h>"] = false, -- used to move between windows
			["<C-l>"] = false,
			["<CR>"] = { callback = sidebar("select"), desc = "Open file or folder" },
			["<C-s>"] = { callback = sidebar("select", "vertical"), desc = "Open in split to the right" },
			["<C-x>"] = { callback = sidebar("select", "horizontal"), desc = "Open in split below" },
			["-"] = { callback = sidebar("close_or_parent"), mode = "n", desc = "Close left side (full screen: go up)" },
			["q"] = { callback = sidebar("close"), mode = "n", desc = "Close" },
		},
		view_options = {
			show_hidden = true, -- g. hides or shows them
			is_hidden_file = function(name)
				return name ~= ".." and vim.startswith(name, ".") -- always keep ".." to go up
			end,
		},
	},
}
