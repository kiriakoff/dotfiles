return {
  'folke/trouble.nvim',
  keys = {
    -- v3 не открывает пустую панель: без диагностик покажет "No results" — это норма
    { '<leader>xx', '<cmd>Trouble diagnostics toggle<cr>', desc = 'Trouble: диагностики' },
    { '<leader>xs', '<cmd>Trouble symbols toggle<cr>', desc = 'Trouble: символы файла' },
    { '<leader>xq', '<cmd>Trouble qflist toggle<cr>', desc = 'Trouble: quickfix' },
  },
  opts = {},
}
