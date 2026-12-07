return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  keys = {
    -- Все бинды текущего буфера (в т.ч. объявленные плагинами)
    { "<leader>?", function() require("which-key").show({ global = false }) end, desc = "Buffer Local Keymaps (which-key)" },
  },
  opts = {
    -- Задержка перед показом попапа (мс). 1000 вместо дефолтных 200 —
    -- чтобы попап не выскакивал при случайном задевании лидера.
    delay = 1000,
    -- Зеркала русской раскладки (создаёт langmapper) нигде не показывать:
    -- в их desc есть маркер "LM (translate/feedkeys ...)". Проверка lhs на
    -- кириллицу (UTF-8: байты 0xD0–0xD1) — страховка на случай смены маркера.
    filter = function(mapping)
      if mapping.desc and mapping.desc:find("LM (", 1, true) then
        return false
      end
      return not (mapping.lhs and mapping.lhs:find("[\208\209]"))
    end,
  },
}
