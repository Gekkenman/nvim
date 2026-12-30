return {
  "folke/todo-comments.nvim",
  dependencies = { "nvim-lua/plenary.nvim" },
  opts = {
		-- extra keyword, the default ones (TODO, FIX, NOTE...) keep working
		keywords = {
			FEEDBACK = { icon = "\u{f075} ", color = "#FF9E3B" },
			QUESTION = { icon = "\u{f059} ", color = "#A970FF" },
		},

		-- jump to next todo
		vim.keymap.set("n", "]t", function()
		  require("todo-comments").jump_next()
		end, { desc = "Next todo comment" }),
		
		-- jump to preveious todo
		vim.keymap.set("n", "[t", function()
		  require("todo-comments").jump_prev()
		end, { desc = "Previous todo comment" }),

		vim.keymap.set("n", "<leader>td", "<cmd>TodoTelescope<cr>", { desc = "Todo: Telescope in current working directory" })
  }
}
