-- Корень проекта для файлового поиска и дерева:
-- 1) вверх по дереву до .git;
-- 2) иначе первый каталог внутри ~/Code (проекты без git; ~/Code лежит
--    в корне $HOME на всех машинах, включая мак);
-- 3) иначе — cwd nvim.
local function root()
  local git = vim.fs.root(0, ".git")
  if git then
    return git
  end

  local path = vim.api.nvim_buf_get_name(0)
  path = path ~= "" and vim.fs.normalize(path) or vim.uv.cwd()

  local code = vim.uv.os_homedir() .. "/Code"
  if path:sub(1, #code + 1) == code .. "/" then
    local first = path:sub(#code + 2):match("^[^/]+")
    if first then
      return code .. "/" .. first
    end
  end

  return vim.uv.cwd()
end

return { root = root }
