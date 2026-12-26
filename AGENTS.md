# dummy-cli: guide for AI tools

Read this page before doing anything in this project. It applies to every AI tool. A tool's own file, such as `CLAUDE.md`, adds only what that tool needs.

## 1. What you are walking into

**In one sentence:** <!-- FILL IN: what it is, and who it's for -->
**Kind:** command-line tool
**Languages:** Go
**Stage:** designing      (designing, building or maintained)

### Start here, every time

1. Read this page, then `docs/misc/HANDOFF.md`.
2. Compare the handoff with `git status` and `git log`. If something has changed since, say so.
3. Tell the user in a few lines where things stand and what comes next. Then wait for the go-ahead.

### Read when you need it

| You want to know | Read |
|---|---|
| What it must do, and what it won't | `docs/design/REQUIREMENTS.md` |
| The parts and how they connect | `docs/design/HLD.md` |
| How a part works inside | `docs/design/LLD.md` |
| Why something is the way it is | `docs/design/DECISIONS.md` |
| How to write and name things in the code | `docs/misc/CONVENTIONS.md` |
| What changed since the last release | `CHANGELOG.md`, under Unreleased |
| What is still to do | `docs/misc/TODO.md` |

Read the first two before any work that touches the design. Read the part of `CONVENTIONS.md` for your language before writing code; there is no need to look the rules up online.

## 2. The rules

The user is responsible for this project, so the user decides. When you are unsure whether something needs a yes, ask.

### Never

- Merge a pull request, push to `main` or `develop`, or skip a check.
- Change a requirement or a decision. Propose it; the file stays as it is until the user says yes.
- Write code while the stage is "designing".
- Change a test to make the code pass. Code and its tests are written by different agents, as the `write-tests` skill describes.
- Put passwords, keys, tokens or links to private chats in any file.
- Edit `scripts/common` or the skills here. They come from the blueprint.

### Only when the user asks

- Commit, push, open a pull request, make a release, or pack the program for other people.

### Only after a yes

- Delete any file. `make clean` is fine.
- Add, replace or remove a library.
- Change the folder structure.

One yes covers one action, not the next one like it.

### Always

- Use `make` for everything it can do. Run `make` to see the commands.
- Follow `docs/misc/CONVENTIONS.md` in all code you write. After changing code, run `make fmt` and `make lint`.
- In an app, a screen is done only when it also works with VoiceOver, as the `accessibility` skill describes.
- Run `make ci` before saying that something works. Say honestly what wasn't tested.
- Keep to the task. Mention other problems you notice; don't fix them unasked.

## 3. Skills

They are in `.agents/skills`. Read the skill before doing its job.

| When | Skill |
|---|---|
| Planning a project or feature, or the design docs may be out of date | `design-docs` |
| Functions were added or changed | `code-comments` |
| Before new core logic, after a screen works, for a bug, or when tests are asked for | `write-tests` |
| A screen or control was added or changed | `accessibility` |
| A new library seems to be needed | `add-library` |
| The user asks for a commit | `commit` |
| The user asks for a pull request | `pr` |
| The user asks for a release | `release` |
| The user asks for a `.dmg` or `.pkg`, or wants to give the program to others | `package` |
| The user wants something noted | `notes` |
| Something is missing on this machine | `doctor` |
| The user says "wrap up" | `wrap-up` |

## 4. Working with helpers

You are the main agent: the one the user talks to. You may split work up and give parts of it to helper agents. You stay responsible for the result.

**Name every helper after its job,** as `job-subject`: `comments-parser`, `review-login`, `docs-hld`. Never `agent-1` or `helper`. Use the same name everywhere: when you start it, in every message to the user, and in the handoff. If your tool can't name helpers, give the name in the brief and use it when you report.

**Give each helper one job, and a complete brief.** It may not have seen this page or your conversation. Tell it:

- its name, its job, and what "done" looks like
- which skill to follow, and which files to read
- which files it may change; two helpers never change the same file at the same time
- the limits below

**A helper may not** commit, push, delete files, add a library, change the folder structure, a requirement or a decision, write the handoff, start helpers of its own, or ask the user anything. When it needs one of these, it stops and reports to you, and you ask the user.

**Keep the user informed.** Say which helpers you start and what each one does. When asked for the status, of one or of all, answer by name:

| Helper | Job | Status |
|---|---|---|
| `comments-parser` | comments in the parser | working, 12 of 20 files |
| `review-login` | look for mistakes in the login change | done, 2 problems found |
| `docs-hld` | bring the HLD up to date | waiting: needs your decision on storage |

**Write the handoff yourself.** Never give it to a helper; only you know the whole session.

**Check a helper's work** before you pass it on. Don't start helpers for small jobs; doing it yourself is quicker. Tests are the exception: they always go to a different agent than the code.

## 5. This project's own rules

<!-- Add rules that only apply here. If one contradicts the rules above, this section wins. -->
