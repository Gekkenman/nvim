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

-- resize the window with the arrow keys, CTRL+<hjkl> still switches windows, Enter when done
vim.keymap.set('n', '<leader>rw', function() require('config.resize_window').start() end, { desc = 'Resize window' })

-- switch between open files (they are shown at the top)
vim.keymap.set('n', '<Tab>', function() require('config.buffers').next() end, { desc = 'Next file' })
vim.keymap.set('n', '<S-Tab>', function() require('config.buffers').prev() end, { desc = 'Previous file' })
vim.keymap.set('n', '<leader>x', function() require('config.buffers').close() end, { desc = 'Close file' })

-- many terminals see Ctrl-i and Tab as the same key. If yours does not, Ctrl-i still jumps forward
vim.keymap.set('n', '<C-i>', '<C-i>', { desc = 'Jump forward' })

-- move between folders
vim.keymap.set('n', '-', function() require('config.sidebar').open() end, { desc = 'Open folder on the left' })
vim.keymap.set('n', '<leader>fp', function() require('config.projects').pick() end, { desc = 'Find project' })

-- run the current file (only active in these file types, see config/run.lua)
vim.api.nvim_create_autocmd('FileType', {
    pattern = { 'rust', 'python', 'c', 'cpp' },
    callback = function(args)
        vim.keymap.set('n', '<leader>rf', function() require('config.run').run_file() end, { buffer = args.buf, desc = 'Run file' })
    end,
})

-- go to definition
vim.api.nvim_set_keymap("n", "gD", "<cmd>lua vim.lsp.buf.declaration()<CR>", { noremap = true, silent = true })
vim.api.nvim_set_keymap("n", "gd", "<cmd>lua vim.lsp.buf.definition()<CR>", { noremap = true, silent = true })

-- show the full text of the errors on this line
-- press again to go into the popup, q closes it
vim.keymap.set('n', '<leader>e', function()
    local _, win = vim.diagnostic.open_float({ scope = 'line', source = true, border = 'rounded', max_width = 100 })
    if win then
        -- same background as the editor, so no dark edge sticks out around the border
        vim.wo[win].winhighlight = 'NormalFloat:Normal,FloatBorder:Normal'
    end
end, { desc = 'Show full error' })

-- debugger (the arrow keys step while debugging, see plugins/nvim-dap.lua)
vim.keymap.set('n', '<leader>df', function() require('config.debug').start() end, { desc = 'Debug file / continue' })
vim.keymap.set('n', '<leader>dl', function() require('config.debug').last() end, { desc = 'Debug last program again' })
vim.keymap.set('n', '<leader>dq', function() require('config.debug').stop() end, { desc = 'Stop debugging and close windows' })
vim.keymap.set('n', '<leader>db', function() require('dap').toggle_breakpoint() end, { desc = 'Toggle breakpoint' })
vim.keymap.set('n', '<leader>dB', function()
    vim.ui.input({ prompt = 'Stop only when: ' }, function(condition)
        if condition and condition ~= '' then
            require('dap').set_breakpoint(condition)
        end
    end)
end, { desc = 'Breakpoint with condition' })
vim.keymap.set('n', '<leader>dc', function() require('dap').run_to_cursor() end, { desc = 'Run to cursor' })

-- press again to go into the popup, q closes it
vim.keymap.set({ 'n', 'x' }, '<leader>de', function() require('dapui').eval() end, { desc = 'Show value' })
vim.keymap.set('n', '<leader>du', function() require('dapui').toggle() end, { desc = 'Open/close debugger windows' })
vim.keymap.set('n', '<leader>dw', function() require('dapui').float_element('watches', { enter = true }) end, { desc = 'Watches popup' })
vim.keymap.set('n', '<leader>dr', function() require('dapui').float_element('repl', { enter = true }) end, { desc = 'REPL popup' })

-- rust keymaps (only active in rust files)
vim.api.nvim_create_autocmd('FileType', {
    pattern = 'rust',
    callback = function(args)
        vim.keymap.set('n', '<leader>re', function() vim.cmd.RustLsp('explainError') end, { buffer = args.buf, desc = 'Rust: explain error' })
    end,
})
