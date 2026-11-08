# Claude Code: `programs.claude-code`

Декларативный конфиг Claude Code через модуль Home Manager. Заметка с объяснениями: «Claude Code в Nix» в базе Obsidian (`20_Areas/AI`).

| Путь | Куда попадает | Что это |
|---|---|---|
| `default.nix` | — | модуль: настройки, разрешения, hooks |
| `CLAUDE.md` | `~/.claude/CLAUDE.md` | глобальные правила для всех сессий |
| `skills/obsidian-note/` | `~/.claude/skills/obsidian-note/` | как писать заметки в базу |
| `skills/vagrant-lab/` | `~/.claude/skills/vagrant-lab/` | как писать Vagrantfile под libvirt |
| `skills/realtext/` | `~/.claude/skills/realtext/` | `/realtext`: текст без нарративного почерка AI (StoryScope) |
| `skills/pinok/` | `~/.claude/skills/pinok/` | `/pinok`: стиль «чётко с матом» и мягкие пинки по приоритетам |
| `commands/*.md` | `~/.claude/commands/` | `/note`, `/explain`, `/cka-task`, `/vault-review`, `/en` |
| `hooks/guard-bash.sh` | `~/.claude/hooks/` | блокирует разрушительные команды в любом режиме |

## Подключение

1. В `home/home.nix` добавить `./claude` в `imports`.
2. В `home/dev.nix` убрать `claude-code` из `home.packages`: пакет ставит модуль.
3. `git add home/claude` (flake не видит файлы вне индекса).
4. `nh os switch --ask`.

## Важно

- `mutableSettings = true`: `~/.claude/settings.json` остаётся обычным файлом. `/plugin`, `/model`, `/config` пишут в него как раньше, а при каждом `switch` объявленные здесь ключи накладываются поверх. Удалённое из Nix из файла само не исчезнет.
- Skills заданы по одному (`skills.<имя> = ./skills/<имя>`), а не `skills = ./skills`: путь заменил бы весь `~/.claude/skills`, куда Claude Code пишет сам.
- Hook-скрипт использует `jq` из `shell.nix`. Уведомления идут через `notify-send` (libnotify) в mako.
