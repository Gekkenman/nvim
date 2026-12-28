return {
	'nvim-telescope/telescope.nvim', tag = 'v0.2.2',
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
		vim.keymap.set("n", "<leader>cf", builtin.buffers, { desc = "Telescope change file" })
	end
}
