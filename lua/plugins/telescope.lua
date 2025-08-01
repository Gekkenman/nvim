return {
	'nvim-telescope/telescope.nvim', tag = '0.1.8',
	dependencies = { 'nvim-lua/plenary.nvim',
		{ 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' }
	},
	config = function()
		require("telescope").setup({
			extensions = { fzf = {} }
		})

		require("telescope").load_extension("fzf")

		local builtin = require("telescope.builtin")
		vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = 'Telescope find files' })
		vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = 'Telescope find help' })
		vim.keymap.set("n", "<leader>en", function()
			builtin.find_files{
				cwd = vim.fn.stdpath("config")
			}
		end,
			{ desc = "Telescope edit neovim" })
	end
}
