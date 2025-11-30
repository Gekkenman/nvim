return {
	"mason-org/mason.nvim",
	config = function ()
		require("mason").setup({
			log_level = vim.log.levels.DEBUG
		})
	end,
	opts = {
		ensure_installed = {
			"clang",
			"basedpyright",
			"django-template-lsp",
			"lua-language-server lua_ls"
		}
	}
}
