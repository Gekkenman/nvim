return {
	"mason-org/mason.nvim",
	config = function ()
		require("mason").setup()
	end,
	-- language servers to install are listed in mason-lspconfig.lua
}
