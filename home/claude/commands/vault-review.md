---
description: Еженедельное ревью базы знаний Obsidian
allowed-tools: Bash(git log *), Bash(git diff *), Bash(git status *)
---

База: `~/Documents/knowlage-base-for-obsidian`.

Изменения за неделю: !`git -C ~/Documents/knowlage-base-for-obsidian log --since="7 days ago" --name-only --pretty=format:"%h %ad %s" --date=short`

Сделай ревью и выдай отчёт (ничего не правь):
1. **Что добавилось** — список заметок, по одной строке о каждой.
2. **Сироты** — заметки за неделю, на которые не ссылается ни один MOC.
3. **Битые ссылки** — `[[...]]` на несуществующие файлы в изменённых заметках.
4. **Frontmatter** — заметки без `tags`, `type`, `status` или с `status: draft` дольше месяца.
5. **Пробелы** — сверь с таблицей покрытия CKA в `35_live-strategy/01_devops-roadmap/README.md`: что закрыто, что ещё нет.
6. **Проверь знания** — 5 вопросов по темам недели. Ответы не пиши, жди моих.

В конце предложи 3 конкретных действия на следующую неделю.
