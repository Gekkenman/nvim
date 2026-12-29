return {
	'nvim-telescope/telescope.nvim', tag = 'v0.2.2',
	dependencies = { 'nvim-lua/plenary.nvim',
		{ 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' }
	},
	config = function()
		-- close the selected file in the list of open files
		local function close_file(prompt)
			require("telescope.actions.state").get_current_picker(prompt):delete_selection(function(selection)
				require("config.buffers").delete(selection.bufnr)
				return vim.fn.buflisted(selection.bufnr) == 0 -- keep it in the list if you chose cancel
			end)
		end

		require("telescope").setup({
			extensions = { fzf = {} },
			pickers = {
				-- also look in dotfiles, but not in .git
				find_files = { find_command = { "rg", "--files", "--hidden", "--glob", "!**/.git/*" } },
				live_grep = { additional_args = { "--hidden", "--glob", "!**/.git/*" } },
				buffers = {
					sort_mru = true, -- last used file first
					mappings = {
						i = { ["<C-x>"] = close_file },
						n = { ["<C-x>"] = close_file },
					},
				},
			},
		})

		require("telescope").load_extension("fzf")

		local builtin = require("telescope.builtin")
		vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = 'Telescope find files' })
		vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = 'Telescope find text in files' })
		vim.keymap.set("n", "<leader>fd", builtin.diagnostics, { desc = 'Telescope find errors' })
		vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = 'Telescope find help' })
		vim.keymap.set("n", "<leader>cf", builtin.buffers, { desc = "Telescope change file" })
	end
}
