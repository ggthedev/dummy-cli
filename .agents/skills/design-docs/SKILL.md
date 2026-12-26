---
name: design-docs
description: Write and update the engineering docs in docs/design - requirements, high-level design with the architecture, low-level design and decisions. Use when a project or a larger feature is being planned before any code, when the user asks to update or check the design docs, and as part of every release.
---

# Design docs

The user designs first and codes second, and stays in touch with the engineering through these four files in `docs/design`:

| File | Answers | Changes when |
|---|---|---|
| `REQUIREMENTS.md` | What must it do, and what won't it do? | the user changes what they want |
| `HLD.md` | What are the parts, how do they connect, why this shape? | a part, connection, main flow or outside system changes |
| `LLD.md` | How does each part work inside? | a type, interface, flow, error or limit inside a part changes |
| `DECISIONS.md` | What was chosen, what was rejected, and why? | a choice was made between real alternatives |

Nothing else belongs here. Loose ideas go to the notes, tasks to `TODO.md`, and function detail into code comments.

## Before any code: design it

1. Work through the files in this order: requirements, HLD, LLD. Record decisions as they are made.
2. Ask the user, one question at a time. Don't fill gaps with guesses; put what is unknown under open questions.
3. Offer two or three real options where the choice matters, with your pick and the reason. The user decides.
4. Stop after each file and get the user's approval before starting the next one. Write no code until the HLD is approved.
5. A small tool gets small docs. Delete a section that doesn't apply rather than padding it.

## After code changes: bring them up to date

1. Find what changed. For a release: `git diff "$(./scripts/common/last-tag.sh)"..HEAD` and the commit messages. With no release yet, look at everything.
2. Compare each change with the four files, using the "Changes when" column. A fix that only restores the intended behaviour usually changes nothing.
3. Update text, tables and diagrams together. Rename a part everywhere it appears.
4. Then check the other way round: does everything in `HLD.md` and `LLD.md` still exist in the code?
5. Where code and docs disagree, find out which one is right. If the code was changed on purpose, correct the doc. If the code misses a requirement or an accepted decision, don't rewrite the doc to match; tell the user.
6. Never change `REQUIREMENTS.md` or an accepted decision on your own. Propose it and wait for a yes.

## Recording a decision

Under the title of every decision goes one line, in this form:

`YYYY-MM-DD HH:MM +ZZZZ | working with Tool name | decided by Name | accepted`

- Get the time by running `date '+%Y-%m-%d %H:%M %z'`. Never guess it.
- The tool is the one you are, such as Claude, Codex or Antigravity.
- The person is the one who decided. An AI tool is never the one who decided: if the user hasn't agreed yet, it is an open question, not a decision.
- Give the real alternatives and the user's own reasons. If you add a reason yourself, tell the user so they can check it.

## Writing

- Plain words and short sentences. Say what is true now, not how it got there; history belongs in `DECISIONS.md`.
- Diagrams are Mermaid inside the Markdown, at most about ten boxes each. Check that every box is mentioned in the text.
- Use requirement IDs such as R3 in the other files, so anyone can trace a part back to its reason.
- No passwords, keys, customer names or links to private chats. These files may become public.

## Report

List the files changed with one line on why, anything where code and docs disagree, and the open questions. If nothing needed changing, say what you compared.
