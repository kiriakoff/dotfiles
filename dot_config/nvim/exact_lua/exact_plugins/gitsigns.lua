return {
  'lewis6991/gitsigns.nvim',
  event = { 'BufReadPre', 'BufNewFile' },
  opts = {
    on_attach = function(bufnr)
      local gs = package.loaded.gitsigns
      local map = function(lhs, rhs, desc)
        vim.keymap.set('n', lhs, rhs, { buffer = bufnr, desc = 'Git: ' .. desc })
      end
      map(']h', function()
        if vim.wo.diff then
          vim.cmd.normal({ ']c', bang = true })
        else
          gs.nav_hunk('next')
        end
      end, 'следующий hunk')
      map('[h', function()
        if vim.wo.diff then
          vim.cmd.normal({ '[c', bang = true })
        else
          gs.nav_hunk('prev')
        end
      end, 'предыдущий hunk')
      map('<leader>hp', gs.preview_hunk, 'hunk: превью')
      map('<leader>hb', function() gs.blame_line({ full = true }) end, 'blame строки')
      map('<leader>hd', gs.diffthis, 'diff файла (против index)')
      map('<leader>tb', gs.toggle_current_line_blame, 'blame: вкл/выкл')
    end,
  },
}
