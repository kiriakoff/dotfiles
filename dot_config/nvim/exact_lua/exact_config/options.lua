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
-- fileencoding НЕ ставить: она buffer-local (касалась бы только первого буфера;
-- utf-8 в nvim и так дефолт), а на nomodifiable-буфере (например, панель lazy
-- при первой установке плагинов) nvim 0.12 падает E21: modifiable is off.
opt.clipboard = "unnamedplus" -- Использовать системный буфер обмена

-- Русская раскладка: в normal/visual/operator-pending режимах символы ЙЦУКЕН
-- транслируются в клавиши QWERTY (по физическому расположению), поэтому все
-- бинды и motions работают без переключения раскладки. В insert-режиме langmap
-- не действует — там печатается обычный русский текст.
-- Лидер (space) одинаковый в обеих раскладках, так что <leader>-бинды и так работали.
-- Ограничение: комбинации с Alt langmap не переводит; если зуднет — есть
-- плагин Wansmer/langmapper.nvim, он умнее (умеет и <C-ф>, и insert-режим).
opt.langmap = 'ФИСВУАПРШОЛДЬТЩЗЙКЫЕГМЦЧНЯ;ABCDEFGHIJKLMNOPQRSTUVWXYZ,фисвуапршолдьтщзйкыегмцчня;abcdefghijklmnopqrstuvwxyz,ёЁ;`~'
