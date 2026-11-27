# dotfiles

Конфиги, управляемые [chezmoi](https://www.chezmoi.io) — менеджером dotfiles:
он хранит файлы в source-каталоге (этот репозиторий) и по команде
разворачивает их в `$HOME`.

## Новая машина

```bash
chezmoi init --apply <repo-url>
```

