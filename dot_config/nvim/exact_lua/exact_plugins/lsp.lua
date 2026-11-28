return {
  'neovim/nvim-lspconfig',
  lazy = false, -- LSP нужен сразу при открытии файла
  dependencies = {
    -- Менеджер серверов, которых нет в пакетах дистрибутива (напр. ansiblels)
    { 'mason-org/mason.nvim', opts = {} },
    -- Каталог JSON-схем: подключается ниже к yamlls
    { 'b0o/schemastore.nvim' },
  },
  config = function()
    --- Диагностика: как показывать ошибки/предупреждения
    vim.diagnostic.config({
      severity_sort = true,
      underline = true,
      virtual_text = { spacing = 2, prefix = '●' },
      float = { border = 'rounded', source = 'if_many' },
    })

    --- Кейmapы LSP и inlay hints при присоединении сервера к буферу
    vim.api.nvim_create_autocmd('LspAttach', {
      desc = 'LSP: кейmapы и inlay hints',
      callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        if not client then
          return
        end

        local map = function(lhs, rhs, desc)
          vim.keymap.set('n', lhs, rhs, { buffer = args.buf, desc = 'LSP: ' .. desc })
        end
        map('gd', vim.lsp.buf.definition, 'к определению')
        map('gD', vim.lsp.buf.declaration, 'к объявлению')
        map('gi', vim.lsp.buf.implementation, 'к реализации')
        map('gr', vim.lsp.buf.references, 'все ссылки на символ')
        map('K', vim.lsp.buf.hover, 'документация под курсором')
        map('<leader>rn', vim.lsp.buf.rename, 'переименовать символ')
        map('<leader>ca', vim.lsp.buf.code_action, 'быстрое исправление')
        map('<leader>d', vim.diagnostic.open_float, 'подробности диагностики')
        map(']d', function() vim.diagnostic.jump({ count = 1, float = true }) end, 'следующая диагностика')
        map('[d', function() vim.diagnostic.jump({ count = -1, float = true }) end, 'предыдущая диагностика')

        -- Inlay hints (подсказки типов/параметров у rust_analyzer) — где сервер умеет
        if client:supports_method(vim.lsp.protocol.Methods.textDocument_inlayHint) then
          vim.lsp.inlay_hint.enable(true, { bufnr = args.buf })
        end
      end,
    })

    --- Точечные настройки серверов
    -- lua_ls: пусть понимает глобальную vim-таблицу (пригодится для правки этого конфига)
    vim.lsp.config('lua_ls', {
      settings = {
        Lua = {
          workspace = { checkThirdParty = false },
          diagnostics = { globals = { 'vim' } },
        },
      },
    })

    -- yamlls + schemastore: готовые схемы (GitHub Actions, docker-compose, pre-commit...)
    -- ВАЖНО: rust_analyzer здесь НЕ включаем — его поднимает сам rustaceanvim
    vim.lsp.config('yamlls', {
      settings = {
        yaml = {
          schemaStore = { enable = false, url = '' }, -- каталог берём из плагина
          schemas = require('schemastore').yaml.schemas(),
        },
      },
    })

    --- Включение серверов: запустятся сами для подходящих файлов.
    --- Отсутствующий в PATH сервер просто не подключится (не ошибка).
    vim.lsp.enable({
      'pyright', -- Python: типы, навигация (pacman/brew: pyright)
      'ruff', -- Python: линт + быстрые фиксы (pacman/brew: ruff)
      'bashls', -- Bash (pacman/brew: bash-language-server)
      'lua_ls', -- Lua (pacman/brew: lua-language-server)
      'yamlls', -- YAML + схемы (pacman/brew: yaml-language-server)
      'ansiblels', -- Ansible (:MasonInstall ansible-language-server, нужен node)
    })
  end,
}
