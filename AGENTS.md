# AGENTS.md — source-каталог chezmoi

Это **source directory** chezmoi (`~/.local/share/chezmoi`). Здесь лежат исходники,
которые `chezmoi apply` разворачивает в `$HOME`. Имя файла в source ≠ имя цели:
префиксы и суффиксы кодируют поведение. Пример: файл `dot_zshrc` → `~/.zshrc`.

- Версия: chezmoi v2.74.2 (Homebrew), macOS arm64.
- Конфиг: `~/.config/chezmoi/chezmoi.toml` — создаётся при `chezmoi init`
  (см. раздел про `.chezmoi.toml.tmpl`).
- Репозиторий может быть публичным — секреты сюда не класть (см. «Секреты»).

## Правила работы

1. Любой файл здесь, кроме `AGENTS.md`, `README.md` и спецфайлов `.chezmoi*`,
   потенциально попадёт в `$HOME`. Держать каталог чистым.
2. Шаблоны проверять до apply: `chezmoi execute-template`, `chezmoi diff`.
3. **Кроссплатформенность обязательна**: source общий для macOS (darwin) и Linux-ноута.
   Всё платформенно-зависимое (пути, пакетные менеджеры, systemd, композиторы, шрифты,
   логотипы, роли модификаторов) — только через шаблоны: точечные отличия —
   `{{ if eq .chezmoi.os … }}` внутри `.tmpl`, целиком разные файлы — платформенные
   партиалы + обёртка (плейбук п.2), каталог под одну ОС — строкой в `.chezmoiignore`.
   Сырой файл с платформенной спецификой — баг: при `chezmoi update` он перезапишет
   конфиг другой машины (реальный кейс: fastfetch с CachyOS-логотипом уехал на мак).

## Кодирование имён

| Source | Target | Комментарий |
|---|---|---|
| `dot_zshrc` | `~/.zshrc` | `dot_` → `.` |
| `dot_config/nvim/init.lua` | `~/.config/nvim/init.lua` | каталоги так же |
| `literal_foo.bar` | `foo.bar` | точное имя, для спецсимволов |
| `dot_zshrc.tmpl` | `~/.zshrc` | суффикс `.tmpl` = шаблон |

Файлы/каталоги, начинающиеся с `.`, игнорируются как цели — **кроме** `.chezmoi*`.
Этим удобно пользоваться для партиалов (файл `.bashrc_darwin` не применяется,
но читается через `include`).

### Атрибуты (префиксы)

| Префикс | Эффект |
|---|---|
| `create_` | создать только если ещё не существует, не перезаписывать |
| `modify_` | применить к существующему файлу как шаблон (перезапись содержимым source) |
| `empty_` | даже пустое содержимое = пустой файл (иначе пустой шаблон удаляет цель) |
| `remove_` | удалить цель |
| `symlink_` | создать симлинк на source |
| `private_` | chmod 0600 |
| `readonly_` | chmod 0444 |
| `exact_` | в каталоге оставить только то, что есть в source. **Не рекурсивен**: вычищает только непосредственные элементы каталога; вложенному каталогу нужен свой `exact_`, иначе его лишние файлы выживают (проверено на v2.74.2) |
| `once_` / `onchange_` | для скриптов: один раз / при изменении |
| `before_` / `after_` | порядок скриптов |
| `run_` | это скрипт |
| `external_` | каталог, содержащий git-репозитории с сабмодулями (через externals) |
| `encrypted_` | зашифрованный файл (`.age` / `.asc`) |

Порядок префиксов фиксирован; для скриптов: `run_` → `once_`/`onchange_` →
`before_`/`after_` → `executable_` → `.tmpl`.

## Спецфайлы и каталоги

| Файл / каталог | Назначение |
|---|---|
| `.chezmoidata.<fmt>` и `.chezmoidata/` | статические данные для шаблонов (`json`, `jsonc`, `toml`, `yaml`). **Не шаблонируются!** Нужны движку до старта шаблонов. Несколько файлов мержатся в лексикографическом порядке; мержатся только словари, списки заменяются целиком |
| `.chezmoi.<fmt>.tmpl` | шаблон конфига; исполняется `chezmoi init` / `apply --init` **до** чтения source. Видит `data` конфига, шаблонные и init-функции; НЕ видит `.chezmoidata` и `.chezmoitemplates` |
| `.chezmoiexternal.<fmt>` и `.chezmoiexternals/` | внешние ресурсы: `archive`, `file`, `archive-file`, `git-repo`. Сам файл — шаблон |
| `.chezmoiignore` | шаблон; glob-паттерны **целевых путей** («не применять в `$HOME`», напр. `.config/niri`, не `dot_config/niri`); `!` отрицает паттерн |
| `.chezmoiremove` | паттерны целей на удаление из `$HOME` |
| `.chezmoiroot` | имя подкаталога, который считать корнем source (напр. `home`) |
| `.chezmoiversion` | минимальная версия chezmoi для этого source |
| `.chezmoitemplates/` | разделяемые шаблоны, вызываются `template "имя"` |
| `.chezmoiscripts/` | скрипты, не влияющие на структуру target |

## Переменные шаблонов

Доступны как `.chezmoi.<имя>`: `arch`, `args`, `cacheDir`, `config`, `configFile`,
`destDir`, `executable`, `flags`, `fqdnHostname`, `gid`, `group`, `homeDir`,
`hostname` (fqdn до первой точки), `kernel` (Linux), `os` (`darwin`, `linux`,
`windows`, …), `osRelease` (Linux), `pathListSeparator`, `pathSeparator`,
`rawHomeDir`, `sourceDir`, `sourceFile` (путь шаблона относительно source),
`targetFile` (абсолютный путь цели), `uid`, `username`, `windowsVersion`,
`workingTree`, `version.{version,commit,date,builtBy}`.

Дополнительные переменные — секция `data` конфига и `.chezmoidata`.
Имена переменных: буква, далее буквы/цифры.

Синтаксис: Go `text/template` + функции sprig + функции chezmoi.
Пробелы: `{{-` / `-}}`.

## Динамические импорты — плейбук

Выбор приёма по типу отличий darwin/linux (правило 3 из «Правил работы»):

| Ситуация | Приём | Примеры в repo |
|---|---|---|
| структура общая, отличия точечные (блок/строка/значение) | `.tmpl` + `{{ if eq .chezmoi.os … }}` вокруг блока | `fastfetch/config.jsonc.tmpl` (логотип), `broot/conf.hjson.tmpl` (special_paths) |
| значения различаются, структура общая | данные в `.chezmoidata` с секциями per-OS | `kitty`: тема и `mods.darwin`/`mods.linux` |
| файлы целиком разные | партиалы + обёртка: сырые — `include` (п.2), исполняемые — `template` (п.1/п.3) | п.2 `.bashrc_darwin`/`.bashrc_linux` |
| каталог существует только на одной ОС | одна строка в `.chezmoiignore` (п.4) | `.config/niri`, `.config/environment.d`, `tclaude-sandbox` |

### 1. Разделяемые шаблоны: `.chezmoitemplates/` + `template`

`.chezmoitemplates/alacritty`:

```text
font_size: {{ .fontSize }}
font: {{ .font }}
```

Вызов с аргументами (sprig `dict`):

```text
{{- template "alacritty" dict "fontSize" 12 "font" "DejaVu Sans Mono" -}}
```

Через конфиг: `[data.alacritty.small]` → `{{- template "alacritty" .alacritty.small -}}`.

Важно: внутри вызванного шаблона контекст — то, что передали (не `.` вызывающего).
Передать всё: `{{ template "alacritty" . }}`.

### 2. Целиком разные файлы на разных ОС: платформенные партиалы + обёртка

Основной паттерн «контент darwin/linux не совпадает ни строкой». Партиалы лежат
в source с точкой в начале (не попадают в target), обёртка-таргет собирает нужный:

```text
{{- if eq .chezmoi.os "darwin" -}}
{{-   include ".bashrc_darwin" -}}
{{- else if eq .chezmoi.os "linux" -}}
{{-   include ".bashrc_linux" -}}
{{- end -}}
```

`include` возвращает содержимое как есть, шаблоны внутри НЕ исполняет —
поэтому подходит и для конфигов, где `{{` — часть собственного синтаксиса.
Для партиалов, которые сами являются шаблонами, — `.chezmoitemplates/` +
`{{ template "имя" . }}` (п.1), обёртка синтаксически та же.

- Триммы во всех тегах обёртки (`{{-` / `-}}`) — рендер ровно равен контенту
  выбранного партиала, без лишних пустых строк и переводов. Партиал при этом
  должен заканчиваться собственным переводом строки.
- Рендер обёртки пуст только если пуст партиал. Если на какой-то ОС файла быть
  не должно вовсе — гейтить каталог в `.chezmoiignore` (п.4), а не оставлять
  пустую ветку.
- `include` контекста не получает; `template`/`includeTemplate` исполняют
  партиал с переданным контекстом. Делимитеры из директивы
  `chezmoi:template:` обёртки вызванным шаблоном НЕ наследуются —
  свою директиву партиал пишет сам.

### 3. Шаблон внутри шаблона: `includeTemplate` / `template "...tmpl"`

```text
{{ includeTemplate "dot_gitconfig.tmpl" . }}
```

читает файл и исполняет как шаблон с данным контекстом. Партиалы-шаблоны
удобно класть в `.chezmoitemplates/` и вызывать `{{ template "bashrc_darwin.tmpl" . }}`.

### 4. Один контент в разных местах

`.chezmoitemplates/file.conf` + обёртки `dot_config/A/file.conf.tmpl` и
`dot_B/file.conf.tmpl` (каждая — `{{ template "file.conf" . }}`); в
`.chezmoiignore` исключать обёртки по условию ОС/хоста:

```text
{{ if ne .chezmoi.os "darwin" }}.config/A{{ end }}
```

Важно: паттерны в `.chezmoiignore` — **целевые** пути (`.config/A`), а не
source-имена (`dot_config/A`); префиксы атрибутов здесь уже «сняты».
Неверный паттерн просто не совпадёт ни с чем — и файл молча начнёт применяться.

Для **одиночного файла** проще самогейт в самом шаблоне: обернуть содержимое
`X.tmpl` в `{{- if eq .chezmoi.os "darwin" -}}…{{- end -}}` — на других ОС
рендер пуст, таргет не создаётся/удаляется; глобальный ignore не трогается.
Шаблон должен заканчиваться ровно на `{{- end -}}` без перевода строки,
иначе рендер на «чужой» ОС будет не пустой, а `\n`. Но это гейтит только
**файл**: каталог source (напр. `dot_claude/skills/foo/`) всё равно
создаётся в таргете пустым. Файл в каталоге из многих файлов — не шаблонить,
а весь каталог гейтить одной строкой в `.chezmoiignore`
(пример: `.claude/skills/tclaude-sandbox`).

### 5. Внешние ресурсы: `.chezmoiexternal.<fmt>` (сам — шаблон)

```toml
{{ $ver := "v1.1.1" -}}
["dot_local/bin/age"]
    type = "archive-file"
    url = "https://example.com/tool_{{ $ver }}_darwin_arm64.tar.gz"
    path = "tool"
```

Типы: `archive` (`exact`, `stripComponents`, `include`/`exclude`, `filter.command`
для нестандартных сжатий), `file`, `archive-file` (`path` — член архива),
`git-repo` (`pull.args`). Обновление: `chezmoi apply -R` / `--refresh-externals`,
авто-обновление — `refreshPeriod`.

- Не использовать externals для больших файлов: валидируются при каждом
  diff/apply. Вместо этого — `run_onchange_` скрипт с `git clone`.
- Импорт локального архива: `chezmoi import --strip-components 1 --destination ~/.oh-my-zsh archive.tar.gz`.

### 6. Данные из окружения в шаблонах

```text
{{ $json := output "defaults" "read" "com.apple.dock" | fromJson }}
```

Функции: `output`, `fromJson`, `fromYaml`, `jq`, `lookPath`, `exec`, `stat`,
`lstat`, `glob`, `ioreg` (macOS).
Если результат шаблона — пустая строка, целевой файл **удаляется**
(`empty_` — наоборот, оставить/создать пустым).

### 7. Данные с машины при init: `.chezmoi.toml.tmpl`

```toml
{{- $email := promptStringOnce . "email" "What is your email address" -}}
[data]
    email = {{ $email | quote }}
```

Исполняется `chezmoi init` (и `chezmoi apply --init`) до чтения source.
Доступны: `data` конфига, шаблонные функции, init-функции (`promptStringOnce`,
`promptChoiceOnce`, `promptIntOnce`, …). Недоступны: `.chezmoidata`,
`.chezmoitemplates`. Повторить опрос: удалить ключ из конфига и снова `init`.

## Директивы `chezmoi:template:`

Первая строка файла (или сразу после shebang), из вывода удаляется; поздние
переопределяют ранние; значение в кавычках, если содержит пробелы:

```text
# chezmoi:template:left-delimiter="# [[" right-delimiter=]]
```

Ключи: `left-delimiter` / `right-delimiter` (менять, когда `{{` конфликтует с
содержимым файла; НЕ наследуются вызванным шаблоном), `encoding`
(`utf-8`, `utf-8-bom`, `utf-16-be`/`le` ± `-bom`), `format-indent` /
`format-indent-width` (для `toJson`/`toToml`/`toYaml`), `line-endings`
(`crlf`/`lf`/`native`), `missing-key` (`error` — по умолчанию, `invalid`
→ `<no value>`, `zero`).

## Скрипты

- `run_foo.sh` — на каждом apply (алфавитный порядок); `run_once_foo.sh` —
  один раз на SHA256 контента (переживает переименование); `run_onchange_foo.sh` —
  при изменении (hash считается **после** раскрытия шаблона).
- `before_` / `after_` — до/после остальных; допустим `.tmpl`; исполняемый бит
  не нужен; обязательно начинаться с `#!`.
- Пишутся во временный файл и exec(3); cwd — первый существующий родитель
  в дереве destination.
- Окружение: `CHEZMOI=1`, `CHEZMOI_OS`, `CHEZMOI_ARCH` + `scriptEnv` из конфига.
- Шаблон скрипта раскрылся в пустоту → скрипт не выполняется (паттерн
  условного отключения: `{{ if eq .chezmoi.os "darwin" }}...{{ end }}`).
- Триггер при изменении другого файла: положить файл-зависимость в
  `.chezmoiignore`, а в скрипт — `# dconf.ini hash: {{ include "dconf.ini" | sha256sum }}`.
- Сброс состояния: `chezmoi state delete-bucket --bucket=entryState`
  или `--bucket=scriptState`.
- Тишина в diff/status: `diff.exclude = ["scripts"]`, `status.exclude = ["scripts"]`.

## Рабочий процесс

```bash
chezmoi add ~/.zshrc                 # добавить файл под управление
chezmoi add --template ~/.gitconfig  # добавить как шаблон
chezmoi chattr template ~/.zshrc     # сменить атрибуты (+/-, напр. +private)
chezmoi edit ~/.zshrc                # править source-версию
chezmoi edit --apply ~/.zshrc        # править и сразу применить
chezmoi diff                         # что изменится при apply
chezmoi apply                        # применить всё
chezmoi apply ~/.zshrc               # применить один файл
chezmoi status                       # состояние
chezmoi cd                           # перейти в этот каталог
chezmoi init --apply <repo-url>      # новая машина
chezmoi update                       # git pull + apply
```

## Проверка перед apply

```bash
chezmoi execute-template '{{ .chezmoi.hostname }}'   # одной строкой
chezmoi execute-template < dot_zshrc.tmpl            # раскрыть файл
# ветку чужой ОС рендерят на пробной копии с подменённым условием
# (.chezmoi.os — рантаймовый, флагом не подменяется; ломать условие нельзя —
# теряется гарантия «linux-рендер = текущему файлу на Linux»):
sed 's/eq \.chezmoi\.os "darwin"/false/g' dot_file.tmpl | chezmoi execute-template
chezmoi cat ~/.zshrc                                 # итоговое содержимое
chezmoi data                                         # итоговые данные
chezmoi managed / unmanaged / forgotten / verify     # аудит
chezmoi archive --output=dotfiles.tar.gz             # снапшот
chezmoi doctor
```

## Секреты

- `add.secrets = "warning"` по умолчанию: `chezmoi add` предупредит, если в
  файл попал секрет. Предупреждение не игнорировать.
- Никаких токенов/паролей/ключей в репозитории, даже если он приватный сейчас.
- Из бэкендов установлен только `keepassxc-cli` (БД не настроена);
  `age`/`gpg`/`1password`/`bitwarden` отсутствуют. Шаблонные функции
  `keepassxc*` заработают только после настройки `keepassxc.db` в конфиге.
- Приватные данные в `~/.config/chezmoi/chezmoi.toml` — `chmod 600`.

## Ограничения среды (tclaude sandbox)

> **Всё в этом разделе касается только корпоративного MacBook** (здесь свой
> корпоративный форк Claude Code — `tclaude` с сидбелтом). Ноут на Linux
> использует опенсорсный **opencode** — там этой песочницы нет, и все chezmoi
> операции над целями (`add`, `diff`, `apply` в `~/.config` и `$HOME`) работают
> напрямую, без префикса `!` и без остальных обходов ниже.

- heredoc / here-string в zsh не работают — файлы создавать инструментом Write.
- `curl https://…` требует `--cacert "$NODE_EXTRA_CA_CERTS"` (корпоративный CA).
- `git push`, `brew install` и ряд других команд требуют подтверждения.
- Запись вне проекта, `$TMPDIR` и `~/.claude` запрещена сидбелтом; `~/.local` и
  кэши пакетных менеджеров — записываемы.
- **`~/.config` закрыт ЦЕЛИКОМ** (read+write), исключения — только `git`/`yarn`/`pypoetry`.
  Проверено чтением собранного профиля (`$TMPDIR/seatbelt.sb`): локальные правила из
  `.claude/seatbelt-local.sb` / `~/.claude/tclaude-local.sb` вставляются в НАЧАЛО
  профиля, весь базовый профиль — после них, а SBPL — last-match-wins. Итог: базовые
  deny не лифтятся никак, локальные `.sb` открывают только пути, которых база вообще
  не упоминает. Не тратить время на попытки.
- **Команды с префиксом `!` НЕ обходят сидбелт** (проверено 2026-11-27:
  `! ls ~/.config/kitty` → EPERM — bang-команды порождаются процессом tclaude и
  наследуют песочницу). Штатный обход для защищённых целей — **обычный терминал
  вне tclaude**: пользователь выполняет там `chezmoi add` / `diff` / `apply` и
  вставляет вывод в разговор. После `add` файлы появляются в source-каталоге,
  где агент читает и правит их свободно. Шаблонные команды (`execute-template`,
  `cat`, `data`) читают только source и работают в песочнице и так.
- **In-sandbox chezmoi требует обхода конфига**: chezmoi при старте зондирует
  `~/.config/chezmoi` (сломается с EPERM — каталог появился после первого
  внешнего запуска). Рабочий вызов:
  `XDG_CONFIG_HOME="$TMPDIR/xdg" chezmoi execute-template < dot_config/kitty/core.conf.tmpl`
  (конфиг не нужен — данные шаблонов живут в `.chezmoidata.*`; `init` не запускать).
- Скилы: запись в `~/.claude/skills/**` и в проектный `.claude/**` агентом запрещена
  хуками. Скиллы `chezmoi` и `tclaude-sandbox` управляются самим chezmoi: source
  `dot_claude/skills/<имя>/` → `~/.claude/skills/<имя>/`, ставятся обычным `chezmoi apply`;
  `tclaude-sandbox` macOS-only: файл — чистый markdown, весь каталог гейтится
  одной строкой в `.chezmoiignore`:
  `{{ if ne .chezmoi.os "darwin" }}.claude/skills/tclaude-sandbox{{ end }}`.
  Скиллы Claude Code читает только из подкаталогов `skills/<имя>/SKILL.md` —
  плоский файл в `skills/` не подхватывается.

## Ссылки

- User guide: https://www.chezmoi.io/user-guide/
- Templating: https://www.chezmoi.io/user-guide/templating/
- Reference: https://www.chezmoi.io/reference/
- Зеркало референса: https://github.com/webmalex/chezmoi-1/blob/master/docs/REFERENCE.md
- Пример репозитория: https://github.com/chezmoi/dotfiles
