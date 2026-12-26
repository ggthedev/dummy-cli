---
name: pr
description: Open a pull request from the current working branch into develop, with a clear description. Use only when the user asks for a pull request. For a release into main, use the release skill instead.
---

# Pull request

Open one only when the user asks. Never merge it; that is the user's decision. Asking for a pull request includes pushing this branch, and nothing else.

## Steps

1. **Check the branch.** It must be a working branch, not `develop` or `main`. If there are uncommitted changes, ask whether they belong in it, and follow the `commit` skill for those that do.
2. **Bring it up to date.** Run `git fetch`. If `develop` has moved on and the two clash, tell the user before resolving anything that isn't obvious.
3. **Test.** Run `make ci`. If it fails, stop and show what failed.
4. **Read the whole change** as a reviewer would: `git diff origin/develop...HEAD`. Tell the user about anything that looks wrong or doesn't belong. Then compare the changed code with `docs/misc/CONVENTIONS.md`, above all what the linter can't judge: clear names, simple functions, sensible structure. Fix clear breaches in code this change added; list the rest for the user.
5. **Write the description.** Run `make pr` for the list of commits, then complete it as described below.
6. **Show the user** the title and description. Then push the branch and open the pull request into `develop`: with `gh pr create --base develop` on GitHub, or the host's own tool elsewhere.
7. **Report** the link, and whether the online checks passed.

## Title

The same format as a commit: `feat(ui): add dark mode`. If the pull request is squashed, the title becomes the commit, so it decides the changelog line and the version. With several separate features or fixes, recommend a merge commit, because squashing would leave only one of them in the changelog.

## Description

Keep what `make pr` wrote, and put this in front of it:

- **What and why:** two or three sentences for someone who hasn't followed the work.
- **How to check it:** the steps to see it working.
- **Worth a closer look:** risky parts, choices you made, anything left out. Leave this out if there is nothing.

Tick only the boxes for checks that were really run. Never include private links, customer names or secrets.
