---
name: release
description: Make a release of the project - check the engineering docs, code comments and tests, prepare the version and changelog, and open the pull request into main. Use when the user asks to release, ship, publish or cut a new version.
---

# Release

You prepare the release. The user approves it by merging the pull request into `main`. Never merge that pull request yourself, even if you are able to.

## Steps

1. **Get ready.** Switch to `develop` and pull. Stop if there are uncommitted changes, and ask what to do with them. Run `make version`. If it says no release is needed, tell the user and stop.
2. **Engineering docs.** Follow the `design-docs` skill for everything that changed since the last release.
3. **Code comments.** Follow the `code-comments` skill as a full check of the whole code base, not only the changed files.
4. **Accessibility,** if the project has screens. Follow the `accessibility` skill for every screen.
5. **Tests.** Follow the `write-tests` skill, "At a release". Tests and code stay with different agents here too. If a test shows a bug, stop and tell the user.
6. **Changelog wording.** Run `make changelog`, then rewrite the new lines under Unreleased so a user of the project understands them. Don't add or remove a change.
7. **Run everything.** Run `make ci`. If it fails, stop and tell the user.
8. **Show the user** which docs changed and why, how many comments and tests were added or corrected, what is still untested, what to try with VoiceOver, the new changelog lines, and the next version. Ask whether to go on, and wait for a clear yes. Leave the changes uncommitted; the next step includes them.
9. **Release.** Run `make release DOCS=checked`. It takes a few minutes, because it waits for the checks online.
10. **Hand over.** Give the user the pull request link and say that merging it publishes the release.

## Rules

- `DOCS=checked` is a promise that steps 2 to 5 were done, for the code as it is now. Never use it to get past the check.
- If new work reaches `develop` before the user merges, start again from step 1. The pipeline blocks the merge until you do.
- If `make release` stops, read its message, fix the cause and run it again. Don't push or tag by hand.
- Making a `.dmg` or `.pkg` isn't part of a release. The `package` skill does that, only when the user asks.
