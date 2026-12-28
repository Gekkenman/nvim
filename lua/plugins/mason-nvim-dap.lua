return {
	"jay-babu/mason-nvim-dap.nvim",
	event = "VeryLazy",
	dependencies = {
		"mason-org/mason.nvim",
		"mfussenegger/nvim-dap"
	},
	opts = {
		-- installed automatically if missing ("python" installs debugpy)
		ensure_installed = { "codelldb", "python" },
	}
}
