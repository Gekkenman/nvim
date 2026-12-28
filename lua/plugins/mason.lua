return {
	"mason-org/mason.nvim",
	config = function ()
		require("mason").setup({
			log_level = vim.log.levels.DEBUG
		})
	end,
	-- language servers to install are listed in mason-lspconfig.lua
}
