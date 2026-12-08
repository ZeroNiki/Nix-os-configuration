# Патчи к dwl

Патчи, которые `home/dwl/default.nix` накладывает на `pkgs.dwl` (сейчас dwl 0.9 из nixpkgs) поверх патчей самого nixpkgs. Настройки, которые патчи добавляют, задаются в [`../config.h`](../config.h); как это выглядит в работе — в [`../README.md`](../README.md).

## Список

| Порядок | Файл | Откуда | Что делает |
|---|---|---|---|
| 1 | `gaps.patch` | свой (источник в репо не записан) | Отступы `gappx` для `tile` и `monocle` |
| 2 | `keys-latin.patch` | свой (источник в репо не записан) | Привязки ищутся в латинской раскладке |
| 3 | `btrtile.patch` | [dwl-patches](https://codeberg.org/dwl/dwl-patches/src/branch/main/patches/btrtile), коммит `8a28588`, «btrtile: update for v0.9» (julmajustus), без изменений | Лейаут btrtile — дерево как в bspwm |
| 4 | `btrtile-local.patch` | свой, `[local]` в заголовке | Подгонка btrtile под этот конфиг |
| 5 | `kblayout-local.patch` | свой, `[local]` в заголовке | Индикатор раскладки EN/RU для панели |
| 6 | `numlock-local.patch` | свой, `[local]` в заголовке | Num Lock включён при запуске |
| 7 | `dim-unfocused-local.patch` | [dwl-patches](https://codeberg.org/dwl/dwl-patches/src/branch/main/patches/dim-unfocused) `dim-unfocused-20260927.patch` (Dhruva Sambrani), перенесён на 0.9, `[local]` в заголовке | Затемнение неактивных окон |
| 8 | `namedscratchpads-local.patch` | [dwl-patches](https://codeberg.org/dwl/dwl-patches/src/branch/main/patches/namedscratchpads) `namedscratchpads-0.8.patch` (nshan651), перенесён на 0.9 и дописан, `[local]` в заголовке | Scratchpad-окна по клавише |
| 9 | `floatgeom-local.patch` | свой, `[local]` в заголовке | Размер плавающих окон в `rules[]` |
| 10 | `animation-local.patch` | [dwl-patches](https://codeberg.org/dwl/dwl-patches/src/branch/main/patches/animation) `animation-0.9.patch` (Pi66), перенесён и исправлен, `[local]` в заголовке | Анимация перемещения и открытия окон |
| 11 | `warpcursor.patch` | [dwl-patches](https://codeberg.org/dwl/dwl-patches/src/branch/main/patches/warpcursor) (Ben Collerson), код без изменений, diff снят заново | Курсор переходит в окно, получившее фокус |
| 12 | `sticky-local.patch` | [dwl-patches](https://codeberg.org/dwl/dwl-patches/src/branch/main/patches/sticky) v0.8 (Rutherther, nate zhou), перенесён и дописан, `[local]` в заголовке | Окно на всех тегах |
| 13 | `swallow-local.patch` | [dwl-patches](https://codeberg.org/dwl/dwl-patches/src/branch/main/patches/swallow) `swallow-0.8.patch` (Nikita Ivanov и др.), перенесён и исправлен, `[local]` в заголовке | Терминал прячется за окном, которое из него запустили |

### `gaps.patch`

Меняет `tile()` и `monocle()` в `dwl.c`: окна отстоят на `gappx` от краёв экрана и друг от друга (в `tile` — и между мастером и стопкой). Сама переменная `gappx` (8 px) объявлена в `config.h`, патч её только использует. Это не патч `gaps` из dwl-patches: тот добавляет переключаемое поле `m->gaps` (на него рассчитан `#ifdef BTRTILE_GAPS` в btrtile), здесь его нет.

### `keys-latin.patch`

В `keypress()` раскладка для поиска привязки всегда `0` вместо текущей (`xkb_state_key_get_layout`). Первая раскладка в `xkb_rules` — `us`, поэтому `Win+Q` и остальные привязки срабатывают и на `ru`. Как и без патча, проверяются обычный и Shift-уровни клавиши.

### `btrtile.patch`

Добавляет `btrtile.h` (дерево `LayoutNode`, вставка и удаление окон, расчёт областей, `setratio_h` / `setratio_v`, `swapclients`, `swapsplit`, `togglesplit`) и правки в `dwl.c`: дерево у каждого монитора (`Monitor.root`), лист у каждого окна (`Client.node`), перетаскивание и ресайз плиточных окон мышью без перевода в плавающие. Также меняет `config.def.h`, но тот не используется: nixpkgs подставляет наш `config.h` (`configH`). Настройки (`use_active_for_splits`, `force_split`, `preserve_split`, `split_width_multiplier`, `resize_interval_ms`, `enum Direction`) обязаны быть в `config.h`, иначе сборка падает.

### `btrtile-local.patch`

- Отступы: `half_gap()` / `outer_gap()` берут `gappx` из `gaps.patch` вместо `#ifdef BTRTILE_GAPS` и `m->gaps` из upstream-патча gaps.
- Проверка «активен ли btrtile» по функции (`arrange == btrtile`), а не по символу `"|w|"` — в `config.h` символ другой, `[B]`.
- `resize_split()` ничего не делает под другими лейаутами: там дерево устаревшее.
- `moveresize()`: перетаскивание мышью «на месте» только под btrtile; в остальных лейаутах окно, как в обычном dwl, становится плавающим.
- Новая функция `setfact` для `Win+H` / `Win+L`: `setratio_h` под btrtile, `setmfact` под остальными.

### `kblayout-local.patch`

Функция `kblayout()`, вызывается при старте и на каждое событие модификаторов основной клавиатурной группы (смена раскладки приходит именно так). Если группа xkb изменилась: пишет `kblayout_names[группа]` в `$XDG_RUNTIME_DIR/<kblayout_file>` через `.tmp` + `rename`, читает PID из `$XDG_RUNTIME_DIR/<kblayout_pidfile>` и шлёт `SIGUSR1`, если `/proc/<pid>/comm` равен `kblayout_comm`. Все четыре значения — в `config.h` (`EN`/`RU`, `dwl-kblayout`, `dwl-status.pid`, `dwl-status`). Патч `kblayout` из dwl-patches не подошёл: он есть только для 0.7/0.8 и ещё переключает раскладку отдельно для каждого окна.

### `numlock-local.patch`

В `createkeyboard()`, сразу после того как клавиатура добавлена в общую группу, включает на ней Num Lock: `wlr_keyboard_notify_modifiers()` с битом `XKB_MOD_NAME_NUM` (`Mod2`) в `locked`. Срабатывает для каждой клавиатуры, которую видит dwl: при запуске и при подключении новой (USB, Bluetooth). Включается переменной `numlock` в `config.h` (`1` — включать, `0` — как в обычном dwl). Для `wlr_keyboard_notify_modifiers` подключён `<wlr/interfaces/wlr_keyboard.h>`.

Почему на клавиатуре, а не на группе: wlroots при добавлении в группу переносит на клавиатуру только раскладку, а при каждом изменении модификаторов на клавиатуре копирует её состояние в группу. Num Lock, включённый только на группе, сбросился бы при первом нажатии Shift. Индикатор на клавиатуре wlroots зажигает сам, по состоянию xkb.


### `dim-unfocused-local.patch`

У каждого окна появляется прямоугольник `c->dimmer` цвета `unfocuseddim` (из `config.h`) поверх содержимого. Он включён, пока окно не в фокусе. `toggledimming` выключает затемнение для всех окон, `toggledimmingclient` — для окна в фокусе (поле `neverdim`, его же можно задать в `rules`). Поэтому в `Rule` новое поле `neverdim` между `isfloating` и `monitor`: правила в `config.h` без него не соберутся.

Upstream-файл на 0.9 не ложится, перенесены три хунка:

- `neverdim` добавлен в `Client` рядом с `was_tiled` из btrtile;
- в `focusclient()` условие в 0.9 другое (`!exclusive_focus && !seat->drag`), снятие затемнения добавлено в него;
- `xytonode()`: курсор «проходит» сквозь прямоугольники затемнения до окна под ними (иначе фокус мышью не работал бы на затемнённых окнах).

### `namedscratchpads-local.patch`

Поле `scratchkey` у окна и в `Rule` (последнее, после `monitor`). `togglescratch` ищет окно с ключом из первого элемента команды (`scratchpadcmd[0][0]`, у нас `'s'`). Нет такого окна — запускает команду без первого элемента (`spawnscratch`), есть — прячет (теги `0`) или показывает на текущих тегах. Ключ окну даёт правило в `config.h` по `app_id`.

Отличия от upstream, кроме переноса на 0.9:

- `scratchgeom()`: окно открывается и каждый раз показывается по центру монитора, 2/3 его рабочей области (без патча новое плавающее окно встаёт в левый верхний угол);
- если scratchpad виден на другом мониторе, `togglescratch` переносит его на монитор в фокусе (`setmon`), а не прячет там.

`focusortogglescratch` и `focusortogglematchingscratch` из upstream оставлены, но не привязаны к клавишам. Отсюда два `warning: defined but not used` при сборке, на результат они не влияют.

### `floatgeom-local.patch`

Поля `w` и `h` в `Rule` (после `scratchkey`): размер в долях рабочей области монитора (`m->w`). `applyrules()` запоминает их из последнего подошедшего правила; если окно в итоге плавающее и оба больше `0`, оно открывается этого размера по центру монитора. `0` — размер, который просит клиент, как без патча. Scratchpad по-прежнему берёт `scratchgeom()`. Правила без этих полей в `config.h` тоже собираются: недостающие поля C заполняет нулями.

### `animation-local.patch`

`resize()` больше не ставит окно на место сразу. Она запоминает цель (`anim_to`), а таймер `animation_tick` примерно раз в 16 мс сдвигает рисуемую рамку `anim_cur` от `anim_from` к цели по кривой cubic-bezier. Сам клиент сразу получает итоговый размер, анимируются только положение, рамка, обрезка и вуаль `dim-unfocused`. Новое окно начинает с половины своего размера вокруг центра. При `interact` (перетаскивание мышью, плавающие окна) анимации нет. `rendermon()` придерживает кадр, пока плиточное окно не нарисовалось в новом размере (`serial` из `client_set_size`).

Отличия от upstream:
- вуаль `dim-unfocused` (`c->dimmer`) меняет размер вместе с анимацией;
- `resize()` вызывается на каждый commit клиента (`commitnotify`). Upstream при этом перезапускал анимацию, у видео и прокрутки это происходило каждый кадр. Здесь `wlr_box_equal()` пропускает перезапуск, если цель не изменилась;
- в ветке XWayland `client_set_size` возвращает `0`: в upstream там был `return;` без значения;
- хунк для `tile()` и поле `status` (`CliOpening`) убраны. Рост нового окна из центра делает `resize()` в любом лейауте, включая btrtile.

Настройки `animation_duration` (220 мс) и `animation_curve` лежат в `config.h`.

### `warpcursor.patch`

Функция `warpcursor()` переносит курсор в центр окна. Она срабатывает из `focusclient()` (при `lift`) и из `arrange()`, но только если курсор сейчас не над этим окном и не идёт перетаскивание (`cursor_mode != CurNormal`). Если окон нет, курсор уходит в центр монитора. Код upstream не менялся. Файл снят заново поверх предыдущих патчей, потому что upstream ложится только со смещениями и fuzz.

### `sticky-local.patch`

Поле `issticky` в `Client` и проверка в `VISIBLEON`: такое окно видно на любом теге своего монитора. `togglesticky` переключает окно в фокусе. В отличие от upstream, добавлено поле `issticky` в `Rule` (после `w`, `h`), его выставляет `applyrules()`. Так окно может стать sticky уже при открытии, как PiP Firefox.

### `swallow-local.patch`

Новое окно, у которого среди предков (`/proc/<pid>/stat`, до 32 уровней) есть окно с `isterm`, занимает место этого терминала: тот же тег, геометрия, позиция в списке клиентов. Терминал прячется (`swallowedby` в `VISIBLEON`) и возвращается, когда окно закроется. Окно, которое поглотило терминал, получает рамку на `swallowborder` × рамку терминала толще. Плавающие окна и окна с `noswallow` терминал не поглощают. `toggleswallow` вручную поглощает предыдущее окно в фокусе или отдаёт его обратно, `toggleautoswallow` переключает `enableautoswallow`.

Отличия от upstream:
- btrtile: новое окно забирает лист дерева у терминала (`c->node`), а при возврате отдаёт его обратно. Без этого окно делило бы другое окно (терминал уже скрыт и не годится как цель), а лист терминала схлопывался бы. Если закрывается сам терминал (его surface уже unmapped), лист остаётся у окна;
- если один процесс терминала владеет несколькими окнами, выбирается окно в фокусе, а не первое в списке;
- XWayland-окна не читают `c->surface.xdg->initial_commit`: для них это поле другого типа из union. `applyrules()` вызывается для них один раз, из `mapnotify`;
- проверяется результат `fscanf` в `parentpid()`, убрана повторённая строка в `swallow()`.
## Порядок и почему он важен

Порядок задаёт список `patches` в `default.nix`. Каждый патч снят с дерева, где уже наложены предыдущие. Это видно по строкам `index` для `dwl.c` (проверено наложением на исходник dwl 0.9):

```
dwl 0.9          4cfd0fd
+ gaps           2173923
+ keys-latin     88b001a
+ btrtile        a93e78a   (в самом патче index 4cfd0fd..: он снят с чистого dwl и ложится со сдвигом строк)
+ btrtile-local  30d8bd1   (в патче index a93e78a..30d8bd1)
+ kblayout-local 58c4a88   (в патче index 30d8bd1..58c4a88)
+ numlock-local  3401e93   (в патче index 58c4a88..3401e93)
+ dim-unfocused-local    eb4b87c   (в патче index 3401e93..eb4b87c)
+ namedscratchpads-local 5c90702   (в патче index eb4b87c..5c90702)
+ floatgeom-local        11902de   (в патче index 5c90702..11902de)
+ animation-local        b2336e9   (в патче index 11902de..b2336e9)
+ warpcursor             82e7f67   (в патче index b2336e9..82e7f67)
+ sticky-local           7b2e5d1   (в патче index 82e7f67..7b2e5d1)
+ swallow-local          fc2141f   (в патче index 7b2e5d1..fc2141f)
```

- `btrtile-local.patch` правит `btrtile.h` и строки `dwl.c`, которые добавляет `btrtile.patch`, поэтому только после него.
- `btrtile-local.patch` и `gaps.patch` берут одну и ту же `gappx` из `config.h`, чтобы отступы были одинаковыми во всех лейаутах. Текстово они не пересекаются, но `btrtile-local.patch` снят поверх `gaps.patch`.
- `kblayout-local.patch` и `numlock-local.patch` сняты поверх всех предыдущих: номера строк в их хунках — от уже пропатченного `dwl.c`.

Новый патч добавлять в конец списка и снимать с дерева, где уже наложены все остальные. Новый файл flake увидит только после `git add`.

## Если патч перестал применяться

Обычно после `nix flake update`, когда в nixpkgs приходит новая версия dwl. В логе сборки (`nix log /nix/store/<хеш>-dwl-<версия>.drv`) будет `Hunk #N FAILED at …` и имя файла.

1. Посмотреть, что за версия пришла:

   ```bash
   nix eval --raw --inputs-from /etc/nixos nixpkgs#dwl.version
   ```

2. Наложить патчи по очереди на чистый исходник и найти первый сломанный:

   ```bash
   src=$(nix build --no-link --print-out-paths --inputs-from /etc/nixos nixpkgs#dwl.src)
   work=$(mktemp -d)
   cp -r "$src"/. "$work" && chmod -R u+w "$work" && cd "$work"
   git init -q && git add -A && git commit -qm upstream
   for p in gaps keys-latin btrtile btrtile-local kblayout-local numlock-local dim-unfocused-local namedscratchpads-local floatgeom-local animation-local warpcursor sticky-local swallow-local; do
     patch -p1 --no-backup-if-mismatch < /etc/nixos/home/dwl/patches/$p.patch || { echo "FAILED: $p"; break; }
     git add -A && git commit -qm "$p"
   done
   ```

3. Починить:
   - `btrtile.patch` — взять версию под новый dwl из [dwl-patches](https://codeberg.org/dwl/dwl-patches/src/branch/main/patches/btrtile) целиком, без ручных правок (правки живут в `btrtile-local.patch`), и записать коммит dwl-patches в коммит репо.
   - свои патчи (`gaps`, `keys-latin`, `*-local`) — откатить неудачную попытку (`git checkout . && git clean -fd`), внести изменения вручную по `.rej` или по старому патчу, затем снять заново:

     ```bash
     git diff > /etc/nixos/home/dwl/patches/<имя>.patch
     ```

     Строку описания `[local] …` в начале всех `*-local.patch` сохранить (`patch` пропускает текст перед первым `diff`). После этого `git commit -qam <имя>` и продолжить со следующего патча: все последующие снимаются с дерева, где уже лежит исправленный.

4. Проверить сборку и тестовым вложенным dwl (см. [`../README.md`](../README.md#тест-без-выхода-из-сессии)), затем:

   ```bash
   nixos-rebuild build --flake /etc/nixos#gigabyte-nixos
   ```

Если в новой версии dwl переименовали функцию, которую вызывает патч, ошибка будет не `Hunk FAILED`, а ошибка компиляции в `dwl.c` / `btrtile.h` — смотреть тот же лог.
