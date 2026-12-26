---
name: notes
description: Add a note to the project's docs/misc/NOTES.md, stamped with the time and the tool. Use when the user asks to note something down, add a note or remember something for this project.
---

# Notes

`docs/misc/NOTES.md` is the user's loose notepad. The only fixed part is the heading of each entry.

## Steps

1. Get the time by running `date '+%Y-%m-%d %H:%M %z'`. Never guess it.
2. Append to the end of the file, with an empty line before the heading:

   ```markdown
   ## 2026-12-26 03:33 +0530 | Claude

   The note.
   ```

   The name is the tool you are, such as Claude, Codex or Antigravity.
3. Reply with the note you added, in one line.

## Rules

- Write what the user said, in their words, only tidied up. Don't add headings, analysis or next steps they didn't ask for.
- Never change, reorder or delete earlier entries. If something has changed, add a new note that says so.
- No passwords, keys, tokens or links to private chats. The file may become public.
- Don't commit it unless asked.
- A task belongs in `docs/misc/TODO.md`, and a choice between real alternatives in `docs/design/DECISIONS.md`. If the note is one of those, say so and ask where it should go.
