---
name: wrap-up
description: End a working session by writing docs/misc/HANDOFF.md, so the next AI tool or person can continue without reading everything. Use when the user says wrap up, hand off, that's it for today, or that they are switching to another tool.
---

# Wrap up

When the user says "wrap up", write the handoff straight away. Don't ask whether they want one.

`docs/misc/HANDOFF.md` is a whiteboard, not a diary. It holds only where things stand now, and each handoff replaces the one before. Earlier versions are in git.

**Only the main agent writes it, itself.** Never start a helper agent for this. If you are a helper, don't touch the file; report to the main agent.

## Steps

1. **Collect.** Run `git status`, `git log --oneline -10` and `date '+%Y-%m-%d %H:%M %z'`, and go through this session. If helpers are still working, wait for them or stop them first, and write under "Half done" what each one, by name, left unfinished.
2. **Put lasting things where they belong,** so the handoff can stay short:
   - a decision the user made: `docs/design/DECISIONS.md`
   - a new task, bug or idea: `docs/misc/TODO.md`, and remove tasks that are done
3. **Replace the whole file** with the form below. At most one page. Leave out a heading that has nothing under it.
4. **Check it** as if you knew nothing about this session: could you continue from this page alone?
5. **Tell the user** in two or three lines what the next step is, and what is not committed or not pushed. Commit only if they ask. Without a push, the handoff can't be seen on another machine or in the cloud.

## The form

```markdown
# Handoff

2026-12-26 03:48 +0530 | Claude | chat `full chat ID`
Branch `feat/dark-mode`, last commit `3bc1a44`, uncommitted changes: yes

## Where things stand
Two or three sentences: what is being worked on, and what works right now.

## Done in this session

## Half done
What was started, where it stopped, and in which file.

## Next
The next steps in order. The first one is concrete enough to start on.

## Waiting for a decision
What the user still has to decide, with the options.

## Watch out
Traps, failed attempts, and tests that fail for a known reason.

## Read before continuing
Only the files this work needs.
```

## The chat ID

It lets the full conversation be found again. Read it from the variable of the tool you are, and write `not available` if it is empty. Never guess it.

| Tool | Variable |
|---|---|
| Claude | `CLAUDE_CODE_SESSION_ID` |
| Codex | `CODEX_THREAD_ID` |
| Antigravity | `ANTIGRAVITY_CONVERSATION_ID` |

## Rules

- Say honestly what doesn't work. "Should work" means it wasn't tested; write that.
- No passwords, keys, customer names or links to private chats.
- If two branches both changed the file, keep the newer handoff whole. Don't mix them.
