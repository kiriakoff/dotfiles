-- Корень проекта для файлового поиска и дерева — см. config/project.lua
local root = require('config.project').root

return {
  'ibhagwan/fzf-lua',
  -- Загружается при первом нажатии любой из клавиш ниже
  keys = {
    { '<leader>ff', function() require('fzf-lua').files({ cwd = root() }) end, desc = 'Файлы проекта' },
    { '<leader>fg', function() require('fzf-lua').live_grep({ cwd = root() }) end, desc = 'Grep по проекту (live)' },
    { '<leader>fb', function() require('fzf-lua').buffers() end, desc = 'Буферы' },
    { '<leader>fr', function() require('fzf-lua').oldfiles() end, desc = 'Недавние файлы' },
    { '<leader>fh', function() require('fzf-lua').helptags() end, desc = 'Справка :h по слову' },
    { '<leader>;', function() require('fzf-lua').commands() end, desc = 'Команды (fzf)' },
    { '<leader>ss', function() require('fzf-lua').lsp_document_symbols() end, desc = 'Символы файла' },
    { '<leader>sS', function() require('fzf-lua').lsp_live_workspace_symbols() end, desc = 'Символы проекта (live)' },
    -- Варианты через fzf: вместо мгновенного прыжка — список с превью
    { '<leader>gd', function() require('fzf-lua').lsp_definitions() end, desc = 'Определения (fzf)' },
    { '<leader>gr', function() require('fzf-lua').lsp_references() end, desc = 'Ссылки (fzf)' },
  },
  opts = {},
}
