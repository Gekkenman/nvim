return {
  'benomahony/uv.nvim',
  config = function()
    -- its own default is <leader>x, but that closes a file (see config/remap.lua)
    require('uv').setup({ keymaps = { prefix = '<leader>u' } })
  end,
}
