return {
  'nvim-lualine/lualine.nvim',
  event = 'VeryLazy',
  opts = {
    options = {
      icons_enabled = true, -- nerd-шрифт есть (firacode nerd font в kitty)
      component_separators = '|',
      section_separators = { left = '', right = '' },
      globalstatus = true, -- один статусбар на все сплиты
      -- theme = 'auto' (по умолчанию) — подстраивается под onedark сам
    },
    sections = {
      lualine_c = { { 'filename', path = 1 } }, -- относительный путь к файлу
      lualine_x = { 'diagnostics', 'diff', 'filetype' }, -- diff подтянется из gitsigns
    },
  },
}
