local opt = vim.opt

opt.expandtab = true -- Преобразовать табы в пробелы
opt.smarttab = true -- Умная вставка табов
opt.smartindent = true -- Автоматические отступы
opt.tabstop = 2 -- Какой ширины выглядит символ таба в файле
opt.softtabstop = 2 -- На сколько колонок двигает/удаляет Tab и Backspace
opt.shiftwidth = 2 -- Размер отступа для >> и <<

opt.number = true -- Показывать номера строк
-- opt.relativenumber = true
-- opt.numberwidth = 2 -- Ширина колонки с номерами
opt.fillchars = { eob = " " } -- Убрать символ ~ в конце буфера (визуальный мусор)

opt.ignorecase = true -- Игнорировать регистр при поиске
opt.smartcase = true -- Но учитывать, если в запросе есть заглавные буквы

opt.termguicolors = true -- Поддержка 24-bit цветов
opt.mouse = "a" -- Включить мышь во всех режимах
opt.wrap = true -- Автоматический перенос длинных строк

opt.undofile = true -- Сохранять историю отмен между сессиями
opt.swapfile = false -- Отключить swap-файлы (они раздражают)

-- Маргины от краёв окна: курсор никогда не подходит к границе ближе,
-- чем на 10 строк сверху/снизу и 10 колонок слева/справа — «редактировать
-- на краю» больше не бывает. sidescrolloff действует при wrap off
-- (сейчас wrap = true, так что он про запас).
opt.scrolloff = 8
opt.sidescrolloff = 8
-- fileencoding НЕ ставить: она buffer-local (касалась бы только первого буфера;
-- utf-8 в nvim и так дефолт), а на nomodifiable-буфере (например, панель lazy
-- при первой установке плагинов) nvim 0.12 падает E21: modifiable is off.
opt.clipboard = "unnamedplus" -- Использовать системный буфер обмена

-- Русская раскладка: в normal/visual/operator-pending режимах символы ЙЦУКЕН
-- транслируются в клавиши QWERTY (по физическому расположению), поэтому все
-- бинды и motions работают без переключения раскладки. В insert-режиме langmap
-- не действует — там печатается обычный русский текст.
-- Пунктуация тоже на местах: ж=; э=' х=[ ъ=] б=, ю=. и с шифтом Ж=: Х={ Ъ=}
-- Б=< Ю=> — т.е. Shift+ж открывает командную строку (та же физическая клавиша,
-- что Shift+; в EN). Символы , . / : " существуют в ОБОИХ раскладках, поэтому
-- в langmap их не вносят — иначе ломается EN-сценарий (рекурсия трансляции).
-- Символы ; , " | \ в langmap экранируются бэкслешем (:h langmap) — делаем это
-- через vim.fn.escape, а не руками (каноническая схема из dotfiles habamax/Wansmer).
local function lm_escape(str)
	return vim.fn.escape(str, [[;,."|\]])
end
local en_lower = [[`qwertyuiop[]asdfghjkl;'zxcvbnm,.]]
local ru_lower = [[ёйцукенгшщзхъфывапролджэячсмитьбю]]
local en_upper = [[~QWERTYUIOP{}ASDFGHJKL:"ZXCVBNM<>]]
local ru_upper = [[ЁЙЦУКЕНГШЩЗХЪФЫВАПРОЛДЖЭЯЧСМИТЬБЮ]]
opt.langmap = table.concat({
	lm_escape(ru_upper) .. ";" .. lm_escape(en_upper),
	lm_escape(ru_lower) .. ";" .. lm_escape(en_lower),
}, ",")
