# Home Manager: пользователь `nellaror`

Пользовательская часть системы. `home.nix` подключается из `flake.nix` как `home-manager.users.nellaror` (с `useGlobalPkgs`, `useUserPackages` и `backupFileExtension = "hm-bak"`) и импортирует остальные файлы. Аргументы `username`, `theme`, `font` приходят из `flake.nix` (`home-manager.extraSpecialArgs`).

| Путь | Что там | README |
|---|---|---|
| `home.nix` | `imports`, имя и каталог пользователя, `stateVersion`, git + delta, `xdg.enable` | этот |
| `shell.nix` | zsh, starship, fzf, zoxide, direnv, atuin, tealdeer, comma, bat, lsd, btop, yazi, fastfetch, CLI-утилиты | этот |
| `dev.nix` | конфиг nvim из `~/.dotfiles`, LSP и форматтеры, сборка плагинов, языки, kubectl/helm/terraform, `PATH` для pipx, провайдер vagrant | этот |
| `apps.nix` | mpv, satty, udiskie, программы по умолчанию (`xdg.mimeApps`), GUI- и TUI-программы, игры | этот |
| `desktop/common.nix` | mako, ghostty, cliphist, wpaperd, kanshi, wlsunset, playerctld, утилиты Wayland | [`desktop/README.md`](desktop/README.md) |
| `tmux.nix` | tmux: панели, окна и сессии вместо сплитов ghostty | этот |
| `dwl/` | dwl, патчи, панель, power-меню, запуск сессии, swaylock, swayidle, fuzzel | [`dwl/README.md`](dwl/README.md) |
| `firefox/` | Firefox (`programs.firefox`), стартовая страница | [`firefox/README.md`](firefox/README.md) |

Палитра и шрифт лежат в корне репо, в [`theme/`](../theme/README.md): они нужны и системе.

`backupFileExtension = "hm-bak"`: если на месте файла, которым управляет Home Manager, уже лежит обычный файл, он переименовывается в `<имя>.hm-bak`, а не ломает активацию.

## zsh

`shell.nix`, `programs.zsh` (zsh — shell по умолчанию, включён в [`hosts/system`](../hosts/system/README.md)). `~/.zshrc` генерирует Home Manager (`dotDir` = домашний каталог, файл лежит там же, где всегда). Конфиг перенесён из `~/.dotfiles/.zshrc`, тот файл больше не подключается.

- Автодополнение, `autosuggestion`, `syntaxHighlighting` — опциями Home Manager.
- Промпт — starship (см. ниже). oh-my-zsh не загружается; из него остались только алиасы плагина `git` (`gst`, `ga`, `gc`, `gp`, `gco`, …): `initContent` подключает `lib/git.zsh` и `plugins/git/git.plugin.zsh` прямо из пакета `oh-my-zsh`. Вместо плагина `copyfile` — функция `copyfile <файл>` (содержимое в буфер обмена через `wl-copy`).
- `TERM` не задаётся: его ставит терминал (`xterm-ghostty`). Раньше здесь был `TERM=xterm-256color`, и nvim терял undercurl, протокол клавиатуры kitty и часть цветов. По ssh ghostty сам копирует свой terminfo на хост или подставляет `xterm-256color` (`ssh-terminfo`, `ssh-env` в [`desktop`](desktop/README.md#терминал-ghostty)).
- Переменные: `MANPAGER="less -R"`, `MANOPT="-L ru_RU.UTF-8"` (man по-русски, где есть перевод; локаль `ru_RU.UTF-8` для этого сгенерирована в `configuration.nix`), `VAGRANT_DEFAULT_PROVIDER=libvirt` (в `home.sessionVariables`). В `PATH` добавлен `~/.local/bin` (для `pipx`).

### Промпт: starship

`programs.starship` повторяет раскладку прежнего `~/.p10k.zsh` (стиль Pure): каталог и git (ветка серым, состояние красным: `!` изменено, `+` в индексе, `?` новые файлы, `✘` удалено, `=` конфликт; `⇡⇣` и `≡` — голубым) слева, справа на той же строке — контекст kubectl и namespace в скобках (голубым; виден, когда в kubeconfig задан `current-context`, чтобы `kubectl delete` не ушёл не в тот кластер), время команды дольше 3 с, активный virtualenv, `user@host` (только по ssh и под root), на второй строке — `❯` (красный после ошибки). Цвета ANSI, их красит тема ghostty.

Шелл без oh-my-zsh и p10k стартует быстрее: `zsh -i -c exit` — 0,11–0,13 с против 0,18–0,20 с (замер на этой машине, instant prompt p10k был выключен). Starship прижился, переключатель на oh-my-zsh + powerlevel10k из конфига убран; вернуть его можно из истории git (`git log -S 'prompt = "starship"' -- home/home.nix`).

### Алиасы

| Алиас | Команда |
|---|---|
| `v` | `nvim` |
| `nv` | `nvim` |
| `cat` | `bat` |
| `ls` | `lsd` |
| `l` | `lsd -lh` |
| `la` | `lsd -lah` |
| `du` | `dust` |
| `df` | `duf` |
| `k` | `kubectl` |
| `h` | `helm` |
| `mkdir` | `mkdir -p` |
| `c` | `clear` |
| `fetch` | `fastfetch` |
| `md` | `nvim -R`: читать Markdown (рендер и картинки в nvim, см. [Neovim](#neovim-из-dotfiles)) |

`y` — не алиас, а функция-обёртка yazi (`programs.yazi.shellWrapperName = "y"`): открывает yazi и после выхода делает `cd` в каталог, где он был закрыт.

## Git и CLI-утилиты

git и delta — в `home.nix`, остальное — в `shell.nix`.

| Программа | Настройка |
|---|---|
| `git` | `user.name`, `user.email`, `init.defaultBranch = "main"` |
| `delta` | пейджер для diff в git (`enableGitIntegration`) |
| `fzf` | `--height 40% --layout=reverse --border`, превью через `bat`; в zsh `Ctrl+T` (файлы) и `Alt+C` (cd). `Ctrl+R` отдан atuin: `historyWidget.command = ""` |
| `zoxide` | `z <часть пути>`, `zi` — выбор через fzf |
| `direnv` + `nix-direnv` | `.envrc` в каталоге загружается при `cd` в него и выгружается при выходе (после одного `direnv allow`). `use flake` берёт dev shell из `flake.nix` проекта, nix-direnv кеширует его и защищает от сборки мусора. `hide_env_diff`: одна строка `direnv: loading`, без списка переменных |
| `atuin` | история команд в SQLite: `Ctrl+R` ищет по всей истории, с каталогом, кодом выхода и длительностью каждой команды. Только локально (`auto_sync = false`), без проверки обновлений. Стрелка вверх остаётся обычной историей zsh (`--disable-up-arrow`). `Enter` подставляет команду в строку, второй `Enter` выполняет (`enter_accept = false`). Старая история импортируется один раз: `atuin import zsh` |
| `tealdeer` | `tldr <команда>` — короткие примеры вместо man. Страницы скачиваются при первом запуске, потом обновляются таймером (`enableAutoUpdates`) |
| `nix-index` + `comma` | `, <команда>` — запустить программу из nixpkgs без установки; на неизвестную команду zsh подсказывает, в каком пакете она есть. База готовая, из input `nix-index-database` (обновляется вместе с `flake.lock`), локально ничего не индексируется |
| `bat` | замена `cat` (алиас) |
| `lsd` | `enableZshIntegration = false`: её алиасы `ls`/`ll`/`la`/`lt` конфликтуют с алиасами выше |
| `btop` | тема от Stylix (`home/stylix.nix`), остальное по умолчанию |
| `yazi` | файловый менеджер, обёртка `y` |
| `fastfetch` | маленький логотип NixOS, ключи `os`, `kernel`, `uptime`, `pkgs`, `wm`, `term`, `shell`, `memory`, цвета ANSI (красит тема терминала) |

```bash
, cowsay hi        # скачать и запустить без установки
nix-locate bin/ffmpeg   # в каком пакете файл
```

Конфиги всех этих программ генерирует Home Manager, `stow` больше не используется (и не установлен).

## Neovim из `~/.dotfiles`

Сам nvim ставит система: `programs.neovim` в [`hosts/system`](../hosts/system/README.md#редактор-только-neovim), там же `EDITOR=nvim` и `vi`/`vim` → nvim; nano и vim убраны. Здесь, в `dev.nix`, — только ссылка на конфиг:

```nix
xdg.configFile."nvim".source = config.lib.file.mkOutOfStoreSymlink ".../.dotfiles/.config/nvim";
```

`~/.config/nvim` — симлинк прямо на каталог в `~/.dotfiles`, а не копия в `/nix/store`. `vi` и `vim` — тот же nvim, поэтому тоже с этим конфигом. `~/.vimrc` не подключается, `~/.dotfiles/.vimrc` не удалён.

**Почему не обычный `source = ./путь`:** тогда конфиг копируется в `/nix/store`, а он только для чтения. lazy.nvim переписывает `lazy-lock.json` при каждом обновлении плагинов и не смог бы этого сделать. С `mkOutOfStoreSymlink` правки в `~/.dotfiles` действуют сразу, без пересборки.

**Markdown вместо glow.** `.md` читается в nvim: `md файл.md` (`nvim -R`). В `~/.dotfiles` (`lua/config/specs/markdown.lua`) render-markdown.nvim рисует заголовки, таблицы и чекбоксы, а snacks.nvim (модуль `image`) показывает картинки внутри текста через kitty graphics protocol, который понимает ghostty. Для этого в `dev.nix` стоит `imagemagick`: snacks конвертирует им всё, кроме PNG. Проверка: `:checkhealth snacks`.

Обратная сторона: `~/.dotfiles` не входит в этот репо. На новой машине его нужно склонировать отдельно, иначе ссылки будут вести в никуда. Сам dotfiles-репозиторий здесь не документируется.

## LSP и форматтеры из Nix, а не из mason

LSP-серверы и форматтеры для nvim ставятся пакетами в `home.packages` (`dev.nix`), списки `ensure_installed` у mason в конфиге nvim пустые.

**Почему:** mason скачивает готовые бинарники, собранные для обычных (FHS) дистрибутивов: они динамически слинкованы и ищут библиотеки и загрузчик по путям вроде `/lib64`, которых в NixOS нет, поэтому часто не запускаются. Пакеты из nixpkgs собраны под NixOS и просто лежат в `PATH`.

| Назначение | Пакеты |
|---|---|
| LSP | `lua-language-server`, `pyright`, `ruff` (`ruff server`, линтер Python), `typescript-language-server`, `clang-tools` (clangd + clang-format), `bash-language-server`, `yaml-language-server`, `vscode-langservers-extracted` (jsonls), `terraform-ls`, `nixd` |
| Форматтеры, линтеры | `stylua`, `ruff` (Python: сортировка импортов и форматирование вместо `isort` + `black`), `nixfmt`, `prettier`, `shfmt`, `codespell`, `shellcheck` (его сам запускает `bash-language-server`, когда он есть в `PATH`), `hadolint` (Dockerfile; в nvim через nvim-lint, `lua/config/specs/coding.lua` в `~/.dotfiles`) |
| Сборка плагинов | `gcc`, `gnumake` (telescope-fzf-native, парсеры treesitter), `tree-sitter`; `fd` — для `find_files` в telescope |

`nixd` в конфиге nvim (`lua/config/plugins/lsp.lua` в `~/.dotfiles`) настроен на этот flake: пакеты — из `inputs.nixpkgs`, опции — NixOS из `nixosConfigurations.gigabyte-nixos` и Home Manager из его `home-manager.users`, поэтому автодополнение и hover соответствуют ревизии из `flake.lock`. В conform: `python = { "ruff_organize_imports", "ruff_format" }`, `nix = { "nixfmt" }`.

Новый LSP: найти пакет и добавить его в `home.packages` в `dev.nix`, в конфиге nvim — включить сервер без установки через mason.

```bash
nix search --inputs-from /etc/nixos nixpkgs <имя>
```

## tmux

`tmux.nix`, `programs.tmux`. Сплиты, окна и сессии — работа tmux, а не ghostty: те же клавиши работают по ssh, а сессия переживает закрытие окна и обрыв связи. Конфиг близок к стандартному (prefix `Ctrl-b`, стандартные `"` и `%`), чтобы привычки переносились на серверы, где tmux стоит без конфига.

**Запуск.** Каждое окно и вкладка ghostty стартует в новой безымянной сессии (`command` в [`desktop/common.nix`](desktop/README.md#терминал-ghostty)). У неё одной включён `destroy-unattached`: она умирает, как только у неё не остаётся клиентов, то есть при закрытии окна **и при переключении из неё в другую сессию** (`prefix s`). Именованные сессии, созданные вручную (`prefix :new -s lab` изнутри tmux, `tmux new -s lab` снаружи), этой опции не имеют и живут до `kill-session`. Работа, которая должна пережить окно, начинается в именованной сессии.

Мимо tmux запускаются `ghostty -e <команда>` (`nmtui` и `bluetui` с панели, `terminal` в fuzzel) и scratchpad `` Win+` `` (`-e zsh`): `-e` задаёт `initial-command`, а он сильнее `command`.

| Отличие от стандарта | Зачем |
|---|---|
| `escape-time 10` (вместо 500 мс) | без этого `Esc` в nvim срабатывает с задержкой |
| `focus-events on` | `autoread` в nvim замечает файлы, изменённые снаружи |
| `terminal-features xterm-ghostty:RGB:usstyle` | truecolor и undercurl из ghostty доходят до nvim |
| `allow-passthrough on` | картинки snacks.nvim (kitty graphics protocol) проходят к ghostty |
| `mode-keys vi`, `v` / `y` в copy mode | выделение и копирование как в vim; копия уходит в системный буфер через OSC 52, по ssh тоже |
| `base-index 1`, `renumber-windows on` | окна с 1 (`prefix 1` — крайняя левая клавиша), без дыр в нумерации |
| `"`, `%`, `c` с `-c "#{pane_current_path}"` | новая панель или окно открывается в текущем каталоге |
| `prefix h/j/k/l` — переход по панелям, `prefix H/J/K/L` — размер (повторяется без prefix) | перекрывают стандартные `prefix l` (последнее окно) и `prefix L` (последняя сессия); замены — `prefix w` и `prefix s`. Голый `Alt+hjkl` не занят: им nvim меняет размер своих окон |
| `mouse on`, `history-limit 10000` | клик выбирает панель, колесо прокручивает; нативное выделение ghostty — с `Shift` |

Цвета статус-бара — от Stylix (`home/stylix.nix`). Swallow dwl внутри tmux не срабатывает: родитель запущенной программы — tmux-сервер, а не ghostty (см. [`dwl`](dwl/README.md#swallow-и-курсор)).

```bash
tmux ls                     # живые сессии
tmux attach -t lab          # подключиться снаружи tmux
tmux kill-session -t lab
```

## mpv

`apps.nix`, `programs.mpv` со скриптом `mpvScripts.mpris`: mpv виден по MPRIS, и медиа-клавиши (`playerctl`, см. [`dwl`](dwl/README.md#медиа-клавиши)) управляют им так же, как Spotify и Firefox.

## satty: скриншот с пометками

`apps.nix`, `programs.satty`. `Win+Ctrl+S` (см. [`dwl`](dwl/README.md#запуск-программ)) передаёт выделенную через `slurp` область в satty: стрелки, рамки, текст, размытие. Окно плавающее, 80 % монитора (правило `com.gabm.satty` в `dwl/config.h`). `Enter` копирует результат в буфер и закрывает окно, `Ctrl+S` сохраняет в `~/Pictures/Screenshots/` и тоже закрывает. Шрифт текста — моноширинный шрифт системы.

## udiskie: флешки

`apps.nix`, `services.udiskie`: подключённый USB-диск сразу монтируется в `/run/media/nellaror/<метка>`, mako показывает уведомление. Нужен `services.udisks2` (в [`hosts/system`](../hosts/system/README.md)). Значка в трее нет (`tray = "never"`): у dwlb нет трея. Размонтировать перед извлечением: `udiskie-umount -a` (все) или `udiskie-umount /run/media/nellaror/<метка>`.

## Программы по умолчанию

`xdg.mimeApps` в `apps.nix` — Home Manager пишет `~/.config/mimeapps.list` (`xdg-open`, ссылки из программ, «Открыть с помощью»):

| Типы | Программа |
|---|---|
| `application/pdf` | zathura (`org.pwmt.zathura-pdf-mupdf.desktop`) |
| `image/png`, `jpeg`, `gif`, `webp`, `bmp`, `tiff`, `svg+xml`, `avif`, `heif`, `jxl` | `imv` |
| `video/mp4`, `x-matroska`, `webm`, `quicktime`, `x-msvideo`, `mpeg`, `ogg` | `mpv` |
| `text/html`, `x-scheme-handler/http(s)` | Firefox |
| `x-scheme-handler/tg`, `ton`, `tonsite` | Telegram |
| `x-scheme-handler/discord` | vesktop |
| `x-scheme-handler/claude-cli` | Claude Code |

Схемы Telegram, vesktop и Claude Code перенесены из прежнего `mimeapps.list`, который записали сами программы. `xdg.configFile."mimeapps.list".force = true`: программы иногда переписывают этот файл сами, и тогда при следующей активации Home Manager его просто заменит, а не остановится на занятом `mimeapps.list.hm-bak`. Поэтому новые ассоциации добавляются только в `apps.nix`.

```bash
xdg-mime query default application/pdf
xdg-open file.pdf
```

## Пакеты

`home.packages` разнесены по файлам:

| Файл | Группа | Пакеты |
|---|---|---|
| `shell.nix` | CLI / TUI | `ripgrep`, `duf`, `dust`, `jq`, `tree`, `rsync`, `wget`, `socat`, `sshpass`, `strace`, `smartmontools` |
| `dev.nix` | Разработка | `git-lfs`, `glab`, `sops`, `age`, `claude-code` |
| `dev.nix` | nvim: LSP, форматтеры, сборка | см. таблицу выше |
| `dev.nix` | Языки | `nodejs`, `python3`, `python3Packages.pip`, `pipx` |
| `dev.nix` | DevOps | `kubectl`, `kubernetes-helm` (алиасы `k`, `h`), `terraform`, `terraform-ls`, `vagrant` (с `vagrant-libvirt`, провайдер по умолчанию — libvirt) |
| `apps.nix` | GUI | `vesktop` (Discord с нативным Wayland), `telegram-desktop`, `obsidian`, `keepassxc`, `zathura`, `syncthing`, `imv` (картинки), `spotify` (официальный клиент; виден по MPRIS для медиа-клавиш); `mpv` — через `programs.mpv`, Firefox — через `programs.firefox` в [`firefox/`](firefox/README.md) |
| `apps.nix` | TUI | `bluetui` (Bluetooth, открывается и кликом по панели) |
| `apps.nix` | Игры (пользовательское) | `protontricks`, `mangohud`, `prismlauncher`; Steam, gamemode, gamescope — системные, в [`hosts/system`](../hosts/system/README.md) |

Чего здесь нет намеренно:

- **minikube** — не нужен, убран (вместе с ним ушёл и `lib.hiPrio` у `kubectl`: minikube нёс свой, более старый `kubectl`).
- **spotify-player** (и другие клиенты на librespot: ncspot, spotifyd) — вход работает, но Spotify не выдаёт этому аккаунту ключи расшифровки (`audio key error`, [librespot#1649](https://github.com/librespot-org/librespot/issues/1649)), и звука нет. Поэтому стоит официальный `spotify`.
- **plocate** — без `services.locate` его база не создавалась; файлы ищет `fd` (`dev.nix`).
- **neovim** — ставится системой (см. [выше](#neovim-из-dotfiles)).

Утилиты Wayland (`grim`, `slurp`, `wl-clipboard`, `brightnessctl`, `wlr-randr`, `playerctl`) — в [`desktop/common.nix`](desktop/README.md#утилиты), dwl, `dwlb`, `dwl-status`, `dwl-session`, `powermenu` — в [`dwl/default.nix`](dwl/README.md).

`syncthing` здесь только пакет (`apps.nix`): сервис не включён, запускать вручную (`syncthing`).

Добавить или убрать пакет — правка списка в нужном файле, затем:

```bash
nh os switch
```

## stateVersion

`home.stateVersion = "24.11"`. Не менять при обновлениях пакетов; если поднимать — вместе с `system.stateVersion` в `hosts/system/configuration.nix` (см. [`Usage.md`](../Usage.md#переустановка)).
