return {
  'stevearc/conform.nvim',
  event = 'BufWritePre', -- автоформат при сохранении; вручную — <leader>fm
  opts = {
    formatters_by_ft = {
      python = { 'ruff_organize_imports', 'ruff_format' },
      lua = { 'stylua' },
      -- rustfmt не подключаем: rust_analyzer форматирует с учётом edition проекта
      rust = {},
    },
    format_on_save = {
      lsp_format = 'fallback', -- нет своего форматтера — позовёт LSP-сервер
      timeout_ms = 500,
    },
  },
  keys = {
    {
      '<leader>fm',
      function() require('conform').format({ lsp_format = 'fallback', async = true }) end,
      desc = 'Форматирование: файл',
    },
  },
}
