return {
  'nvim-tree/nvim-tree.lua',
  dependencies = { 'nvim-tree/nvim-web-devicons' },
  -- init выполняется при каждом старте nvim, даже до ленивой загрузки плагина:
  -- вешаем детектор «nvim открыли с каталогом» (nvim . / nvim ~/Code/proj).
  -- netrw отключён (см. config/core.lua), поэтому перехватываем сами.
  init = function()
    vim.api.nvim_create_autocmd("VimEnter", {
      desc = "nvim-tree: открыть дерево, если nvim запущен с каталогом",
      callback = function(args)
        if vim.fn.isdirectory(args.file) ~= 1 then
          return
        end

        vim.cmd.cd(args.file)

        -- Пустой буфер, который nvim успел создать для каталога, больше не нужен.
        vim.api.nvim_buf_delete(args.buf, { force = true })

        -- require триггерит ленивую загрузку nvim-tree (lazy применит opts).
        -- Дерево — в корне проекта текущего каталога (см. config/project.lua).
        require('nvim-tree.api').tree.open({ path = require('config.project').root() })
      end,
    })
  end,
  keys = {
    -- Тоггл дерева в корне проекта с подсветкой активного файла: открытие —
    -- в root() от текущего файла (см. config/project.lua), затем tree.find_file
    -- подсвечивает этот файл в дереве. Повторное нажатие закрывает дерево.
    { '<leader>e', function()
        local api = require('nvim-tree.api')
        if api.tree.is_visible({ any_tabpage = true }) then
          api.tree.close()
        else
          api.tree.open({ path = require('config.project').root() })
          api.tree.find_file({ open = false, focus = false })
        end
      end, desc = 'Дерево файлов' },
  },
  opts = {
    -- При переключении буфера дерево подсвечивает его файл (если тот в корне):
    -- дерево всегда показывает, где ты находишься. Корень при этом не меняется
    -- (update_root = false) — он управляется через <leader>e и root().
    update_focused_file = {
      enable = true,
      update_root = false,
    },
    filters = {
      -- gitignored не показываем — дерево отражает проект, а не мусор
      git_ignored = true,
    },
    git = {
      -- статусы файлов (M/A/?) прямо в дереве
      enable = true,
    },
  },
}
