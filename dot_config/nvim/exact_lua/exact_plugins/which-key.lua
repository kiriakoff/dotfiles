return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  keys = {
    -- Все бинды текущего буфера (в т.ч. объявленные плагинами)
    { "<leader>?", function() require("which-key").show({ global = false }) end, desc = "Buffer Local Keymaps (which-key)" },
  },
  opts = {},
}
