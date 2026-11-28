-- Rust: rustfmt — отступ в 4 пробела (глобально у нас 2)
vim.bo.shiftwidth = 4
vim.bo.tabstop = 4
vim.bo.softtabstop = 4

-- rustaceanvim: кейmapы только для rust-буферов (рекомендация из :h rustaceanvim)
local bufnr = vim.api.nvim_get_current_buf()
local map = function(lhs, rhs, desc)
  vim.keymap.set('n', lhs, rhs, { silent = true, buffer = bufnr, desc = 'Rust: ' .. desc })
end
map('<leader>rr', function() vim.cmd.RustLsp('runnables') end, 'cargo: выбор цели для запуска')
map('<leader>rt', function() vim.cmd.RustLsp('testables') end, 'cargo: тесты')
map('<leader>rm', function() vim.cmd.RustLsp('expandMacro') end, 'макрос: раскрыть')
map('<leader>re', function() vim.cmd.RustLsp('explainError') end, 'ошибка: объяснение (error index)')
map('<leader>rR', function() vim.cmd.RustLsp('renderDiagnostic') end, 'ошибка: полный rendered diagnostic')
map('<leader>rp', function() vim.cmd.RustLsp('parentModule') end, 'перейти в родительский модуль')
map('<leader>rc', function() vim.cmd.RustLsp('openCargo') end, 'открыть Cargo.toml')
map('<leader>rd', function() vim.cmd.RustLsp('openDocs') end, 'docs.rs для символа')
map('<leader>rh', function() vim.cmd.RustLsp({ 'hover', 'actions' }) end, 'hover actions')
