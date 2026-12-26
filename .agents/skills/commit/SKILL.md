---
name: commit
description: Commit the current changes with a message in the project's format. Use only when the user asks to commit. Never commit on your own initiative.
---

# Commit

Commit only when the user asks, and only what they asked for. Being asked once doesn't cover later work. When a piece of work is finished and tested, say so in one line and wait.

A commit is not a push. Push only if the user asked for that too.

## Steps

1. **Look.** Run `git status` and read the whole diff, staged and unstaged. If there are changes you didn't make, name them and ask whether they belong.
2. **Check the branch.** Never commit on `main` or `develop`; they only accept pull requests. If you are on one of them, make a branch from it first, named after the work: `feat/dark-mode`, `fix/empty-cart`.
3. **Check the content.** No passwords, keys, tokens, private links, build output or leftover debug code. If you find a secret, stop and tell the user.
4. **Test.** Run `make fmt`, then `make ci`. If it fails, don't commit. Show the user what failed.
5. **Split.** One commit for each separate change. A feature and an unrelated fix are two commits. Tests, comments and docs go with the change they belong to.
6. **Write the message,** as described below, and commit.
7. **Report** the message of each commit, and anything left uncommitted.

## Who the commit belongs to

- **The author is the person,** with the name and email already set for the repo. Never change them and never commit as yourself.
- **You are credited below the message** as `Co-authored-by: Name <email>`. The commit check adds this line by itself. If it says it can't tell which tool is running, add your own line, using the address it shows.
- If no author is set, ask the user for it. In a public repo, everyone can see that email address.

## The message

`prefix(scope): message`

| Prefix | For | In the changelog |
|---|---|---|
| `feat` | something new | yes |
| `fix` | a bug fixed | yes |
| `docs` | documentation | yes |
| `refactor` | reorganizing code, same behaviour | no |
| `perf` | making it faster | no |
| `test` | adding or changing tests | no |
| `style` | formatting only, not visual design | no |
| `build` | build setup and dependencies | no |
| `ci` | the pipeline | no |
| `chore` | housekeeping | no |
| `revert` | undoing an earlier commit | no |

- **Scope** says where: `ui`, `core`, `cli` or one the project already uses (`git log --oneline`). Leave it out if none fits. Work on the interface always has `ui`.
- **Message:** start with a verb, small first letter, no full stop, at most about 70 characters. Say what changes for the user, not which files you touched: `fix(core): keep the cart when the app restarts`.
- **Breaking change:** put `!` before the colon and explain below what people must do. It raises the version to the next major number, so check with the user before using it.
- **More detail:** leave an empty line, then say why, if the first line isn't enough.

## If a commit is stopped

Two checks run on every commit. The first formats the code and runs the linter. The second reads the message.

- **The formatter changed files:** look at the changes, add them, and commit again.
- **The linter found problems:** fix the code. Don't switch a rule off or add an exception without the user's yes.
- **The message was rejected:** correct the message.

Never skip the checks with `--no-verify`. If you can't get past one, stop and tell the user.
