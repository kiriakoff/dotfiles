---
name: chezmoi
description: Работа с dotfiles через chezmoi в source-каталоге ~/.local/share/chezmoi — шаблоны (.tmpl), динамические импорты (.chezmoitemplates, include, includeTemplate), данные (.chezmoidata), внешние ресурсы (.chezmoiexternal), скрипты run_/run_once_/run_onchange_, команды add/edit/diff/apply. Использовать при любых изменениях dotfiles, шаблонов или конфигов в этом каталоге.
---

# chezmoi workflow

Этот каталог — **source directory** chezmoi: `dot_zshrc` → `~/.zshrc`,
`.tmpl` — шаблоны (Go text/template + sprig + функции chezmoi).
Полный справочник — `AGENTS.md` в корне каталога, читать первым делом.

## Цикл работы

1. `chezmoi add <файл>` (или `--template`) либо создать `dot_*` / `*.tmpl` прямо здесь.
2. Проверка: `chezmoi execute-template < dot_file.tmpl`, `chezmoi data`, `chezmoi diff`.
3. Применение: `chezmoi apply` (или точечно `chezmoi apply <файл>`).

## Критические правила

- **Кроссплатформенность обязательна**: source общий для macOS и Linux.
  Всё платформенно-зависимое — только через шаблоны: точечные отличия —
  `{{ if eq .chezmoi.os … }}`, целиком разные файлы — партиалы + обёртка
  `include`/`template`, каталог под одну ОС — строка в `.chezmoiignore`.
  Сырой конфиг с платформенной спецификой = баг (перезапишет конфиг другой
  машины). Таблица выбора приёма и примеры — плейбук в `AGENTS.md`.
- **`.chezmoidata.*` НЕ шаблонируются** — только статические данные.
  Динамические данные с машины класть в `data`-секцию `.chezmoi.toml.tmpl`
  (исполняется при `init`), либо добывать в шаблонах: `output` / `fromJson` / `fromYaml`.
- Пустой результат шаблона → **целевой файл удаляется**. Не нужно удаление —
  префикс `empty_` или явное условие.
- Шаблон скрипта `run_*` раскрылся в пустоту → скрипт не запустится
  (это штатный паттерн условного отключения).
- `.chezmoi*` спецфайлы читаются до старта шаблонов; `.chezmoiexternal.*`
  и `.chezmoiignore` сами являются шаблонами.
- Файлы с точкой в начале (кроме `.chezmoi*`) не попадают в target —
  удобно хранить партиалы: `{{ include ".bashrc_darwin" }}`.
- Реальные секреты в репозиторий не коммитить; `add.secrets = "warning"`
  предупреждает при `chezmoi add`. В среде только `keepassxc-cli` (БД не настроена).
- Конфликт `{{` с содержимым файла — директива первой строкой:
  `# chezmoi:template:left-delimiter="# [[" right-delimiter=]]`.

## Динамические импорты (шпаргалка)

- `{{ template "имя" . }}` — из `.chezmoitemplates/`; контекст передаётся явно,
  с аргументами: `{{ template "t" dict "k" "v" }}`.
- `{{ include "файл" }}` — сырое содержимое файла из source (без исполнения шаблонов).
- `{{ includeTemplate "dot_gitconfig.tmpl" . }}` — включить и исполнить как шаблон.
- Один контент в разные пути: обёртки `.tmpl` с `{{ template ... }}` +
  условия по ОС/хосту в `.chezmoiignore` (логика инвертируется: «игнорировать X, если не host»).
- Внешние архивы/файлы/git-repo — `.chezmoiexternal.toml` (сам шаблон),
  обновление `chezmoi apply -R`. Большие файлы — не externals, а `run_onchange_` скрипт.

## Отладка

- `chezmoi diff` — всегда перед apply.
- `chezmoi execute-template '{{ .chezmoi.os }} {{ .chezmoi.arch }}'` — проверить переменные.
- `chezmoi doctor` — проблемы окружения.
- `chezmoi state delete-bucket --bucket=scriptState` — сброс состояния скриптов
  (`entryState` — состояния файлов).

Ограничения песочницы корпоративного мака — отдельный скилл `tclaude-sandbox`.
