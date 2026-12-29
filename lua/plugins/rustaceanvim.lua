return {
	"mrcjkb/rustaceanvim",
	version = "^9",
	lazy = false, -- it only activates itself on Rust files
	build = false, -- pure Lua, so lazy.nvim does not need its luarocks helper
	init = function()
		vim.g.rustaceanvim = {
			server = {
				default_settings = {
					["rust-analyzer"] = {
						checkOnSave = true,
						check = { command = "clippy" }, -- compiler errors + learning tips
					},
				},
			},
			-- the debugger is started from config/debug.lua, it finds codelldb by itself
			dap = { autoload_configurations = false },
		}

		-- clippy only checks saved files. Save by itself, so errors are always up to date
		vim.api.nvim_create_autocmd("FileType", {
			pattern = "rust",
			group = vim.api.nvim_create_augroup("rust_auto_save", { clear = true }),
			callback = function(args)
				vim.api.nvim_create_autocmd({ "InsertLeave", "TextChanged" }, {
					buffer = args.buf,
					group = vim.api.nvim_create_augroup("rust_auto_save_" .. args.buf, { clear = true }),
					nested = true, -- so rust-analyzer notices the save
					callback = function()
						local buf = vim.bo[args.buf]
						local file = vim.api.nvim_buf_get_name(args.buf)
						if buf.buftype == "" and not buf.readonly and vim.fn.filereadable(file) == 1 then
							vim.cmd("silent lockmarks update")
						end
					end,
				})
			end,
		})

		-- hide errors while typing, show them again in normal mode
		vim.api.nvim_create_autocmd("ModeChanged", {
			group = vim.api.nvim_create_augroup("rust_hide_errors", { clear = true }),
			callback = function(args)
				if vim.bo[args.buf].filetype ~= "rust" then return end
				local mode = vim.v.event.new_mode
				local filter = { bufnr = args.buf }
				if mode:match("^i") then
					vim.diagnostic.enable(false, filter)
				elseif mode == "n" and not vim.diagnostic.is_enabled(filter) then
					vim.diagnostic.enable(true, filter)
				end
			end,
		})
	end,
}
