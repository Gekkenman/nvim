return {
	"mason-org/mason-lspconfig.nvim",
	dependencies = { "mason-org/mason.nvim", "neovim/nvim-lspconfig" },
	-- starts every language server installed with Mason
	opts = {
		automatic_enable = {
			exclude = { "rust_analyzer" }, -- rustaceanvim starts this one
		},
	},
}
