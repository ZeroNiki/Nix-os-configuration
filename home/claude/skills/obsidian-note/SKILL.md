---
name: obsidian-note
description: Use when creating, rewriting or linking a note in the Obsidian vault ~/Documents/knowlage-base-for-obsidian, or when asked to turn a work session, project or explanation into a note. Enforces the vault's frontmatter, tags, callouts and MOC linking.
---

# Заметка для базы Obsidian

База: `~/Documents/knowlage-base-for-obsidian`. Прочитай её `CLAUDE.md`, если он ещё не в контексте.

## Порядок работы

1. **Найди место.** Определи папку в `20_Areas/...` по теме. Найди ближайший MOC (`*MOC.md`) этой папки или родителя.
2. **Проверь дубликаты.** `grep -ril "<ключевое слово>"` по базе. Если тема уже есть, дополняй существующую заметку, а не создавай новую.
3. **Посмотри соседей.** Открой 1–2 заметки из той же папки и повтори их стиль: заголовки, callouts, длину.
4. **Напиши заметку** по шаблону ниже.
5. **Свяжи.** Добавь ссылку на новую заметку в MOC (в подходящий callout-блок) и, если уместно, в 1–2 смежные заметки.
6. **Отчитайся** списком: какой файл создан, какие файлы изменены.

## Шаблон

```markdown
---
title: "Название"
aliases: []
tags:
  - area/<область>      # area/devops, area/os, area/development, area/computer-science, area/ai ...
  - topic/<тема>        # topic/kubernetes, topic/linux, topic/nixos ...
type: theory            # theory | howto | reference | cheatsheet | troubleshooting | plan
status: draft           # draft | stable
created: YYYY-MM-DD
updated: YYYY-MM-DD
---

# Название

> [!abstract] Кратко
> 1–2 предложения: что это и зачем.

## Основная часть
Текст, команды, таблицы, Mermaid.

## Связи
- [[<MOC>]]
- [[<смежная заметка>]]

## Источники
- <ссылка на официальную документацию>
```

## Правила

- Язык: русский, термины и команды на английском.
- Имя файла = заголовок, по-русски или по-английски, как у соседей. Без даты в имени.
- Ссылки только `[[вики-ссылками]]` на реально существующие заметки. Перед ссылкой проверь, что файл есть.
- Callouts: `[!abstract]`, `[!info]`, `[!tip]`, `[!warning]`, `[!example]`, `[!success]`.
- Объяснения «на пальцах»: сначала аналогия или суть, потом механизм, потом команды.
- Заметка по действиям (отчёт о проделанной работе): что хотел, что сделал, какие команды, что сломалось и как починил, что осталось. Тип `howto` или `troubleshooting`.
- Не трогай `.obsidian/`, `50_persona/`, `01_Inbox/`.
- Не коммить. Коммиты делаю я.
