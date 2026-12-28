return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main", -- "master" only supports Neovim 0.11
	lazy = false,
	build = ":TSUpdate",
	config = function()
		-- add a language here to install its parser (does nothing if already installed)
		require("nvim-treesitter").install({
			"c", "cpp", "lua", "vim", "vimdoc", "rust", "toml", "query", "markdown", "markdown_inline",
			"bash", "cmake", "css", "desktop", "gitignore", "hyprlang", "ini", "json", "make",
			"puppet", "python", "rasi", "xml", "xresources",
		})

		-- turn on highlighting and indentation for every language with a parser
		vim.api.nvim_create_autocmd("FileType", {
			callback = function(args)
				if not pcall(vim.treesitter.start, args.buf) then
					return
				end
				local lang = vim.treesitter.language.get_lang(args.match)
				if lang and vim.treesitter.query.get(lang, "indents") then
					vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
				end
			end,
		})
	end,
}
