-- My options
-- Docs options link: https://neovim.io/doc/user/options.html#_3.-options-summary

-- Adding line numbers
vim.opt.number = true
vim.opt.relativenumber = true

-- Set tab space to 4
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4

-- Tab settings
vim.opt.smarttab = true
vim.opt.smartindent = true
vim.opt.autoindent = true -- keeps indent from prev line

-- Mode disable
vim.opt.showmode = false

-- Set vertical split default to right
vim.opt.splitright = true

-- Enable break indent
vim.opt.breakindent = true

-- Case-insensitive searching UNLESS \C or one or more capital letters in the search term
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- Keep signcolumn on by default
-- If ther is a error on a line the will be a "!" in front of the line.
-- If this is not turnd on the whole line will shift to the right
vim.opt.signcolumn = 'yes'

-- New screen splits it appears at the bottom
vim.opt.splitbelow = true

-- Shows whitespace and remaps it example to the right (if you don't see it type :set list)		   	 :
vim.opt.list = false
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

-- Preview substitutions live, as you type!
vim.opt.inccommand = 'split'

-- Show which line your cursor is on
vim.opt.cursorline = true

-- Minimal number of screen lines to keep above and below the cursor.
vim.opt.scrolloff = 10

-- show error inline
vim.diagnostic.config({
  virtual_text = true,  -- show inline error messages
  signs = true,         -- show signs in the gutter
  underline = true,     -- underline problematic code
  update_in_insert = false, -- don't show diagnostics while typing
  severity_sort = true, -- sort diagnostics by severity
})

-- Sync clipboard between OS and nvim
vim.opt.clipboard = 'unnamedplus'

-- Remember undo history, so u still works after you close and reopen a file
vim.opt.undofile = true

-- If performing an operation that would fail due to unsaved changes in the buffer (like `:q`),
-- Get a conformation box to save quit or cancel
vim.opt.confirm = true

vim.g.mapleader = " "
vim.g.maplocalleader = " "

