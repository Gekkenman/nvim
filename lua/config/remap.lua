-- Clear highlights on search when pressing <Esc> in normal mode
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- Keybinds to make split navigation easier.
--  Use CTRL+<hjkl> to switch between windows
vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

-- Set leader key
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Go to nvim config
vim.keymap.set('n', '<leader>cn', ':edit $MYVIMRC<CR>', { desc = 'configer neovim'})
vim.keymap.set('n', '<leader>n', ':bnext<CR>', { desc = 'next buffer'})
vim.keymap.set('n', '<leader>p', ':bprev<CR>', { desc = 'previous buffer'})
-- run cpp file
vim.keymap.set('n', '<leader>rcpp', ':!g++ % -o %:r && ./%:r<CR>', { desc = 'run cpp file'})
-- run python file
vim.keymap.set('n', '<leader>rp', ':!python %<CR>', {desc = 'run python file'})
-- go to definition
vim.api.nvim_set_keymap("n", "gD", "<cmd>lua vim.lsp.buf.declaration()<CR>", { noremap = true, silent = true })
vim.api.nvim_set_keymap("n", "gd", "<cmd>lua vim.lsp.buf.definition()<CR>", { noremap = true, silent = true })
-- dap settings
vim.keymap.set('n', '<Down>', ':DapStepOver<CR>', { desc = 'Step over' })
vim.keymap.set('n', '<Right>', ':DapStepInto<CR>', { desc = 'Step into' })
vim.keymap.set('n', '<Left>', ':DapStepOut<CR>', { desc = 'Step out' })
vim.keymap.set('n', '<Up>', ':DapRestartFrame<CR>', { desc = 'Restart frame' })
vim.keymap.set('n', '<leader>b', ':DapToggleBreakpoint<CR>', { desc = 'Toggle breakpoint' })
-- see value under cursor
vim.keymap.set('n', '<leader>de', function()
    require('dapui').eval()
end, { desc = 'Evaluate expression' })

vim.keymap.set('n', '<leader>dee', function()
    require('dapui').eval(nil, { enter = true })
end, { desc = 'Enter evaluation window' })

-- rust keymaps (only active in rust files)
vim.api.nvim_create_autocmd('FileType', {
    pattern = 'rust',
    callback = function(args)
        vim.keymap.set('n', '<leader>rr', function() vim.cmd.RustLsp('runnables') end, { buffer = args.buf, desc = 'Rust: choose what to run' })
        vim.keymap.set('n', '<leader>re', function() vim.cmd.RustLsp('explainError') end, { buffer = args.buf, desc = 'Rust: explain error' })
    end,
})
