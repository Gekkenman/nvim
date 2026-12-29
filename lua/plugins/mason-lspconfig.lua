return {
	"mason-org/mason-lspconfig.nvim",
	dependencies = { "mason-org/mason.nvim", "neovim/nvim-lspconfig" },
	-- starts every language server installed with Mason
	opts = {
		-- installed automatically if missing
		ensure_installed = { "basedpyright", "clangd", "djlsp", "lua_ls", "tombi" },
		automatic_enable = {
			exclude = {
				"rust_analyzer", -- rustaceanvim starts this one
				"djls", -- we use djlsp for Django, two of them give double suggestions
			},
		},
	},
}
