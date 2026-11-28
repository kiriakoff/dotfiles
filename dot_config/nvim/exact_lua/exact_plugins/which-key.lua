return {
  'folke/which-key.nvim',
  event = 'VeryLazy',
  opts = {
    -- Красивые подписи для групп клавиш (сами клавиши подхватываются из desc у кейmapов)
    spec = {
      { '<leader>f', group = 'fzf: поиск' },
      { '<leader>r', group = 'Rust (rustaceanvim) / rename' },
      { '<leader>g', group = 'переходы LSP через fzf' },
      { '<leader>s', group = 'символы LSP' },
      { '<leader>h', group = 'git: hunk-и' },
      { '<leader>t', group = 'toggle' },
      { '<leader>x', group = 'trouble: списки' },
    },
  },
}
