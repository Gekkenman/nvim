return {
  "folke/todo-comments.nvim",
  dependencies = { "nvim-lua/plenary.nvim" },
  opts = {
		-- extra keyword, the default ones (TODO, FIX, NOTE...) keep working
		keywords = {
			FEEDBACK = { icon = "\u{f075} ", color = "#5FD75F" },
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
  },
  config = function(_, opts)
		require("todo-comments").setup(opts)

		-- the plugin forgets the keyword when it redraws only part of a comment,
		-- so always redraw the whole comment block
		local hl = require("todo-comments.highlight")
		local highlight = hl.highlight
		local max_lines = 200

		local function is_comment(buf, row)
			local line = vim.api.nvim_buf_get_lines(buf, row, row + 1, false)[1]
			local col = line and line:find("%S")
			return col and hl.is_comment(buf, row, col - 1)
		end

		hl.highlight = function(buf, first, last, ...)
			if vim.api.nvim_buf_is_valid(buf) and not hl.is_quickfix(buf) then
				local top, bottom = math.max(first - max_lines, 0), last + max_lines
				if is_comment(buf, first) then
					while first > top do
						first = first - 1
						-- stop after the line above: it can be code with a TODO at the end
						if not is_comment(buf, first) then break end
					end
				end
				while last < bottom and is_comment(buf, last + 1) do
					last = last + 1
				end
			end
			return highlight(buf, first, last, ...)
		end
  end,
}
