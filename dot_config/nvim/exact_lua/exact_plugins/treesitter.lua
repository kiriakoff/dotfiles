return {
  'nvim-treesitter/nvim-treesitter',
  lazy = false, -- этот плагин не поддерживает lazy-загрузку
  build = ':TSUpdate', -- после обновления плагина пересобрать парсеры
  config = function()
    -- Плейбуки Ansible определяются как ft 'yaml.ansible' —
    -- регистрируем для него парсер yaml.
    vim.treesitter.language.register('yaml', 'yaml.ansible')

    -- Установить недостающие парсеры (async). Список: :TSInstallInfo
    require('nvim-treesitter').install({
      'rust', 'python', 'yaml', 'bash', 'lua', 'vim', 'vimdoc',
      'markdown', 'markdown_inline', 'toml', 'json', 'query',
    })

    -- Подсветка (и отступы) на treesitter для этих ft
    local fts = {
      'rust', 'python', 'yaml', 'yaml.ansible', 'bash', 'lua', 'vim',
      'vimdoc', 'markdown', 'toml', 'json', 'query',
    }
    -- Не у всех языков есть indent-запросы — включаем только где есть
    local indent_fts = {
      'rust', 'python', 'yaml', 'yaml.ansible', 'bash', 'lua',
      'markdown', 'toml', 'json', 'query',
    }

    vim.api.nvim_create_autocmd('FileType', {
      pattern = fts,
      callback = function(args)
        -- Нет парсера для этого ft — тихо пропустить
        if not vim.treesitter.language.get_lang(args.match) then
          return
        end
        vim.treesitter.start() -- подсветка: :h treesitter-highlight
        if vim.tbl_contains(indent_fts, args.match) then
          -- Экспериментальные отступы вместо smartindent: :h treesitter-indent
          vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end,
    })
  end,
}
