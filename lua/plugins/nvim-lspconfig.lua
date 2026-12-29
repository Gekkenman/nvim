-- Rust is not configured here: rustaceanvim.lua starts rust-analyzer
return {
    "neovim/nvim-lspconfig",
    config = function()
        -- teach the Lua server about Neovim, so it does not complain about "vim"
        vim.lsp.config("lua_ls", {
            settings = {
                Lua = {
                    runtime = { version = "LuaJIT" },
                    workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME } },
                },
            },
        })

        -- only log real errors, or the log file gets very big
        vim.lsp.config("clangd", { cmd = { "clangd", "--log=error" } })

        -- only start the Django server in Django projects
        vim.lsp.config("djlsp", { root_markers = { "manage.py" }, workspace_required = true })
    end,
}
