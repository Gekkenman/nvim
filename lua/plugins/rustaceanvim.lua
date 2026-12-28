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
	end,
}
