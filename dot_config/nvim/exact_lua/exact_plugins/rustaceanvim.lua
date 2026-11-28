return {
  'mrcjkb/rustaceanvim',
  version = '^9', -- стабильная мажорная ветка (требует nvim >= 0.12)
  lazy = false, -- плагин сам отслеживает rust-файлы, lazy-load не нужен
  init = function()
    -- vim.g.rustaceanvim нужно задать ДО открытия rust-файла
    -- (нельзя ставить в after/ftplugin/rust.lua — там уже поздно)
    vim.g.rustaceanvim = {
      server = {
        default_settings = {
          ['rust-analyzer'] = {
            -- проверки делаем clippy'ем — линты приходят прямо в диагностику
            check = { command = 'clippy' },
          },
        },
      },
    }
  end,
}
