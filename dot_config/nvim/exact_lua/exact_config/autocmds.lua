-- Мгновенная подсветка скопированного текста (вспышка IncSearch, 200 мс).
-- Фильтр по operator == "y": TextYankPost срабатывает и на d/c/x/p —
-- чтобы мельтешило только при явном копировании.
vim.api.nvim_create_autocmd("TextYankPost", {
  desc = "Highlight on yank",
  callback = function()
    if vim.v.event.operator == "y" then
      vim.highlight.on_yank({ timeout = 200 })
    end
  end,
})
