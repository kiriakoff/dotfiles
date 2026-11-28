return {
  'saghen/blink.cmp',
  version = '1.*', -- стабильная ветка релизов
  lazy = false, -- должен успеть добавить capabilities до старта LSP-клиентов
  dependencies = { 'rafamadriz/friendly-snippets' },
  opts = {
    keymap = { preset = 'default' }, -- <C-Space> вызвать, Enter принять, <C-e> отменить
    appearance = { nerd_font_variant = 'mono' },
    completion = {
      documentation = { auto_show = true, auto_show_delay_ms = 300 },
    },
    -- Откуда берём подсказки: LSP, пути, сниппеты, слова из буфера
    sources = { default = { 'lsp', 'path', 'snippets', 'buffer' } },
    signature = { enabled = true }, -- подпись функции при вводе аргументов
  },
}
