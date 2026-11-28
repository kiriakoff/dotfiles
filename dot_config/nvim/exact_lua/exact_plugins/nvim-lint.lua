return {
  'mfussenegger/nvim-lint',
  event = { 'BufReadPre', 'BufNewFile' },
  config = function()
    require('lint').linters_by_ft = {
      yaml = { 'yamllint' },
      ['yaml.ansible'] = { 'ansible_lint' }, -- наш filetype из config/filetype.lua
      bash = { 'shellcheck' },
      -- python без линтера: сервер ruff (LSP) сам публикует те же диагностики
    }

    vim.api.nvim_create_autocmd({ 'BufWritePost', 'BufReadPost', 'InsertLeave' }, {
      desc = 'nvim-lint: прогнать линтеры',
      callback = function()
        require('lint').try_lint()
      end,
    })
  end,
}
