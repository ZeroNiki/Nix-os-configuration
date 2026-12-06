# Палитра Everforest и шрифт

`everforest.nix` — цвета Everforest Dark Medium (hex без `#`), общие для рамок dwl, панели, блокировки, лаунчера, уведомлений, терминала и стартовой страницы Firefox. `font.nix` — моноширинный шрифт (см. [ниже](#шрифт)).

Каталог лежит в корне репо, а не в `home/`, потому что нужен и системе (Stylix в `modules/desktop/stylix.nix`), и Home Manager. Модули его не импортируют: `flake.nix` делает `import` один раз и передаёт оба файла всем модулям аргументами — через `specialArgs` (NixOS) и `home-manager.extraSpecialArgs` (Home Manager):

```nix
# flake.nix
theme = import ./theme/everforest.nix;
font = import ./theme/font.nix;
args = { inherit username theme font; };

# любой модуль
{ pkgs, theme, font, ... }:
```

Палитру используют [`home/dwl/default.nix`](../home/dwl/default.nix) (панель, swaylock, fuzzel и `config.h`), [`home/desktop/common.nix`](../home/desktop/common.nix) (mako, ghostty) и [`home/firefox/default.nix`](../home/firefox/README.md) (стартовая страница получает все ключи палитры как CSS-переменные).

**`config.h`** — это C, поэтому цвета в нём записаны заглушками по ключам палитры: `COLOR(0x@bgDim@ff)`. `home/dwl/default.nix` перед сборкой заменяет каждую `@ключ@` на hex из `everforest.nix` (`builtins.replaceStrings`, как у стартовой страницы Firefox) и отдаёт результат в `pkgs.dwl.override { configH = …; }`. Так значения задаются в одном месте; обратная сторона — сам `config.h` из репо как C не скомпилируется, только через `default.nix` (тестовая сборка с `Alt` делает ту же подстановку, см. [`home/dwl`](../home/dwl/README.md#тест-без-выхода-из-сессии)).

## Цвета и где они используются

В `home/dwl/default.nix` цвета переименованы по ролям: `c.bg` = `bg0`, `c.bgAlt` = `bg1`, `c.fg` = `fg`, `c.dim` = `grey1`, `c.accent` = `green`, `c.urgent` = `red`, `c.warn` = `yellow`.

| Ключ | Hex | Роль | Где используется |
|---|---|---|---|
| `bgDim` | `#232a2e` | самый тёмный фон | `config.h`: `rootcolor` (фон без обоев), `fullscreen_bg` |
| `bg0` | `#2d353b` | основной фон (`c.bg`) | dwlb: фон тегов, середины, текст активного и срочного тега; swaylock: фон и заливка кольца; fuzzel: фон; mako: фон; ghostty: `background`; стартовая страница: фон |
| `bg1` | `#343f44` | второй фон (`c.bgAlt`) | swaylock: кольцо в ожидании; fuzzel: выделенная строка; стартовая страница: строка поиска, ссылки |
| `bg2` | `#3d484d` | | mako: `progress-color`; стартовая страница: ссылка под курсором |
| `bg3` | `#475258` | рамки | `config.h`: `bordercolor` (окно без фокуса); стартовая страница: рамка строки поиска, номера ссылок |
| `fg` | `#d3c6aa` | текст (`c.fg`) | dwlb: текст тегов; swaylock: текст; fuzzel: текст, ввод; mako: текст; стартовая страница: часы, текст |
| `grey1` | `#859289` | приглушённый (`c.dim`) | dwl-status: выключенный звук, выключенный Bluetooth; swaylock: кольцо после стирания ввода, раскладка; fuzzel: placeholder; стартовая страница: дата, placeholder |
| `red` | `#e67e80` | ошибка, срочное (`c.urgent`) | `config.h`: `urgentcolor`; dwlb: фон срочного тега; dwl-status: нет сети, батарея ≤ 15 %; swaylock: неверный пароль, Backspace; mako: рамка `critical`; стартовая страница: точка ссылки |
| `yellow` | `#dbbc7f` | предупреждение (`c.warn`) | swaylock: Caps Lock; стартовая страница: точка ссылки |
| `green` | `#a7c080` | акцент (`c.accent`) | `config.h`: `focuscolor` (окно в фокусе); dwlb: фон активного тега; dwl-status: значки; swaylock: проверка пароля, подсветка нажатий; fuzzel: промпт, совпадения, рамка; mako: рамка; стартовая страница: двоеточие часов, фокус поиска, точка ссылки |
| `orange` | `#e69875` | | стартовая страница: точка ссылки |
| `aqua` | `#83c092` | | стартовая страница: точка ссылки |
| `blue` | `#7fbbb3` | | стартовая страница: точка ссылки |
| `purple` | `#d699b6` | | стартовая страница: точка ссылки |

## Stylix

[Stylix](https://github.com/nix-community/stylix) (input `stylix` во `flake.nix`) получает палитру как схему base16 и сам записывает цвета в конфиги программ, для которых у него есть target. Палитра та же: [`modules/desktop/stylix.nix`](../modules/desktop/stylix.nix) раскладывает ключи `everforest.nix` по 16 ролям base16 — так же, как `everforest.yaml` из `base16-schemes`, hex совпадают.

| base16 | Ключ | Роль |
|---|---|---|
| `base00` | `bg0` | фон |
| `base01` | `bg1` | второй фон (кольцо swaylock, строка fzf) |
| `base02` | `bg3` | выделение |
| `base03` | `grey1` | приглушённое, комментарии, ANSI bright black |
| `base04` | `grey2` | тёмный текст |
| `base05` | `fg` | текст |
| `base06`, `base07` | `light1`, `light0` | светлые оттенки (ANSI bright white) |
| `base08`…`base0E` | `red`, `orange`, `yellow`, `green`, `aqua`, `blue`, `purple` | цвета |
| `base0F` | `grey2` | |

`autoEnable = false`: target включены явно, новая программа сама тему не получит.

Курсор — тоже Stylix (`stylix.cursor`): `Bibata-Modern-Classic` из `bibata-cursors`, 24 px. Home Manager ставит `XCURSOR_THEME`/`XCURSOR_SIZE`, тему GTK и ссылку `~/.icons/default` на тему; dwl грузит именно `default`. Размер 24 потому, что dwl задаёт его жёстко (`wlr_xcursor_manager_create(NULL, 24)` и `XCURSOR_SIZE=24` для всего, что запускает), с другим размером курсор над окнами и над фоном был бы разным.

- Система ([`modules/desktop/stylix.nix`](../modules/desktop/stylix.nix)): `console` (палитра TTY, на ней же tuigreet), `fontconfig`, `font-packages`, `gtk` (только `programs.dconf`), `qt` (qt5ct + Kvantum).
- Home Manager ([`home/stylix.nix`](../home/stylix.nix)): ghostty, mako, fuzzel, swaylock, bat, fzf, yazi, starship, mpv, GTK (adw-gtk3), Qt (Kvantum).

Вид сохранён прежним. Где роли Stylix расходятся с тем, что было, модуль программы перебивает значение через `lib.mkForce`:

- mako — рамка `green` (у Stylix `blue`), полоса прогресса `bg2`;
- fuzzel — промпт, совпадения и рамка `green` (у Stylix белый, жёлтый, синий), выделение `bg1`;
- swaylock — стирание ввода `grey1`, Caps Lock `yellow`, текст при проверке и ошибке зелёный и красный, индикатор раскладки без рамки.

Шрифты у ghostty, mako и fuzzel Stylix не трогает (`fonts.enable = false`): он задаёт размер в pt, а Departure Mono чёткий только на 11 px сетке (см. [Шрифт](#шрифт)). У swaylock target шрифт и так не меняет, а картинку отключил `image.enable = false` (остаётся размытый скриншот swaylock-effects).

## Что берёт цвета не отсюда

- **dwl, dwlb, dwl-status, стартовая страница Firefox** — Stylix их не поддерживает, берут `everforest.nix` напрямую (таблица выше).
- **tuigreet** ([`modules/desktop/dwl.nix`](../modules/desktop/README.md)) — `--theme` принимает только имена ANSI-цветов: `border=green;title=green;prompt=green;input=white;text=white;time=gray;action=darkgray;button=yellow`. Оттенок задаёт палитра консоли, а её теперь ставит Stylix (`console.colors`), так что это точные цвета Everforest.
- **fastfetch, starship** (`home/shell.nix`) — ANSI-имена (`green`, `blue`, …). fastfetch получает цвета из ghostty, starship — из палитры `base16`, которую ему пишет Stylix; оба совпадают с `everforest.nix`.

## Как поменять цвет

1. Поменять значение в `everforest.nix`: оно попадёт и в Stylix, и в dwl. Если меняется роль (например, другой акцент), — поменять соответствие в `c = { … }` в начале `home/dwl/default.nix`, в `mkForce` у mako (`home/desktop/common.nix`) и в `base16Scheme` в `modules/desktop/stylix.nix`.
2. В `config.h` ничего менять не нужно: заглушки подставятся при сборке. Чтобы рамки dwl взяли другой ключ палитры, поменять заглушку (`COLOR(0x@bg3@ff)` → `COLOR(0x@grey1@ff)`; последний байт — прозрачность, `ff`).
3. Применить:

   ```bash
   nh os switch
   ```

   fuzzel и swaylock берут новые цвета при следующем запуске, уже работающие mako и ghostty — после перезапуска (`makoctl reload` для mako), GTK- и Qt-программы — после перезапуска программы, TTY — после перезагрузки. dwl, dwlb и `dwl-status` — после выхода из dwl и нового входа.

## Шрифт

`font.nix` — моноширинный шрифт всего рабочего стола: `mono = "DepartureMono Nerd Font"`. Это пиксельный [Departure Mono](https://departuremono.com/) с кириллицей и иконками Nerd Font (пакет `nerd-fonts.departure-mono`). Аргумент `font` используют [`home/desktop/common.nix`](../home/desktop/common.nix), [`home/dwl/default.nix`](../home/dwl/default.nix), [`home/firefox/default.nix`](../home/firefox/README.md) и [`modules/desktop/stylix.nix`](../modules/desktop/stylix.nix) (`stylix.fonts.monospace`: из него Stylix ставит `fonts.fontconfig.defaultFonts.monospace` и устанавливает пакет).

Departure Mono нарисован на сетке 11 px и чёткий только на кратных размерах (11, 22, 33 px), на остальных пиксели получаются разной ширины. Поэтому размеры заданы в пикселях, где программа это позволяет:

| Программа | Размер | Как задан |
|---|---|---|
| ghostty (а значит nvim, zsh, yazi, …) | 22 px | `font-size = 16.5`: ghostty считает пункты при 96 dpi, 16,5 pt = 22 px |
| dwlb | 22 px | `-font "…:pixelsize=22"` |
| fuzzel | 22 px | `font = "…:pixelsize=22"`; с `size=` fuzzel пересчитывает по физическому DPI каждого монитора (`dpi-aware=auto`) |
| mako | 22 px | `"… 22px"` (pango понимает `px`) |
| swaylock | 33 px | `font-size = 33`, cairo считает в пикселях |
| стартовая страница Firefox | 16 / 18 / 12 px | CSS |
| TTY, tuigreet | 24 px | `console.font = "ter-v24n"`, отдельный PSF-шрифт `terminus_font`, в `configuration.nix` |

Поэтому у ghostty, mako и fuzzel шрифт Stylix отключён (`fonts.enable = false` в [`home/stylix.nix`](../home/stylix.nix)). Обычный и с засечками шрифты — по умолчанию Stylix (DejaVu Sans, DejaVu Serif), эмодзи — Noto Color Emoji.

Сменить шрифт: поменять `mono` в `font.nix` и `package` в `stylix.fonts.monospace` (`modules/desktop/stylix.nix`), проверить размеры по таблице выше. Откат на Terminus: `mono = "Terminess Nerd Font";`, `package = pkgs.nerd-fonts.terminess-ttf;`, размеры по его битмапам (12–32 px, ghostty `font-size = 18`). Terminess и JetBrainsMono ещё установлены (`fonts.packages`). TTY — отдельно, `console.font`.
