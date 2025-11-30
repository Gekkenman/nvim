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
