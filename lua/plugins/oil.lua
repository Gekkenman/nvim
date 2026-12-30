-- Browse and change folders as if they are text. Open it on the left with "-"
local function sidebar(name, ...)
	local args = { ... }
	return function()
		require("config.sidebar")[name](unpack(args))
	end
end

-- make oil's popups look like telescope
local popup = {
	border = "rounded",
	win_options = {
		winhighlight = "NormalFloat:TelescopeNormal,FloatBorder:TelescopeBorder,FloatTitle:TelescopeTitle",
	},
}

return {
	"stevearc/oil.nvim",
	lazy = false, -- so "nvim some-folder" opens in oil too
	dependencies = { "echasnovski/mini.icons" },
	init = function()
		-- oil has no setting for a title on the yes/no popup, so add it when the popup opens
		vim.api.nvim_create_autocmd("FileType", {
			pattern = "oil_preview",
			group = vim.api.nvim_create_augroup("oil_popup_title", { clear = true }),
			callback = function()
				if vim.api.nvim_win_get_config(0).relative ~= "" then
					vim.api.nvim_win_set_config(0, { title = " Save changes? ", title_pos = "center" })
				end
			end,
		})
	end,
	opts = {
		confirmation = popup, -- the yes/no question
		progress = popup, -- shown when saving takes a while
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
