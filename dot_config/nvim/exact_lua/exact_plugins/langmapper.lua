return {
  'Wansmer/langmapper.nvim',
  lazy = false,
  priority = 1,
  config = function()
    require('langmapper').setup({})

    -- Дублируем маппинги (включая ленивые keys плагинов и стражи из
    -- config/keymaps.lua) после того, как все успели создать свои бинды.
    -- vim.cmd-ы из argv исполняются до VimEnter, поэтому проверка в headless
    -- тоже проходит. Повторный вызов безвреден (дубли перезаписывают сами себя).
    vim.api.nvim_create_autocmd({ 'VimEnter', 'UIEnter' }, {
      desc = 'langmapper: дублировать маппинги под русскую раскладку',
      callback = function()
        require('langmapper').automapping({ buffer = false })
      end,
    })
  end,
}
