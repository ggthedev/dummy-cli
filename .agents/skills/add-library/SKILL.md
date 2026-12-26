---
name: add-library
description: Check the health of a library and propose it to the user before it is added. Use whenever the work seems to need a new library, package or dependency, or when the user asks whether a library is any good. Never add one without the user's yes.
---

# Add a library

Every new library needs the user's approval, however well known it is. Propose it, then wait. Being asked to build a feature is not approval of the libraries it might need.

## Steps

1. **Is it needed?** Check whether the language's standard library or something already in the project can do the job. A few lines of your own code are often better than a new dependency. Say so if that's the case.
2. **Find two or three candidates** when there is a real choice.
3. **Look up each one now,** in the source below. Never answer from memory; what you remember may be out of date.
4. **Propose,** in the form below, with your pick and the reason.
5. **After a yes,** add it with the language's own tool, at a fixed version, with the lock file. Run `make ci`. If the choice between candidates mattered, record it in `docs/design/DECISIONS.md`.

## Where to look

| Language | Source |
|---|---|
| Go, Rust, Python | deps.dev, and the project's page on its host |
| Dart, Flutter | pub.dev: also check its score, the platforms it supports, and whether the publisher is verified. Avoid one marked as discontinued |
| Swift | Swift Package Index: also check the Swift versions and platforms it supports |
| Objective-C | GitHub. CocoaPods has taken no new versions since December 2026, so prefer a library that also comes as a Swift package |
| C, C++ | GitHub, and the project's own site |

Search for security problems at osv.dev for every language it covers.

## The proposal

```
Library       name and version, with a link
For           what it is needed for, and what it would take to do without
Last release  date
Last activity date of the last merged change
Archived      yes or no
Used by       stars, and packages that depend on it if known
Security      open advisories, or none found
License       name, and whether it fits this project's license
Brings along  how many other libraries come with it
Verdict       healthy, doubtful or avoid, with the reason in one line
```

- **Avoid:** archived, declared abandoned, an open serious security problem, or a license that doesn't fit.
- **Doubtful:** no release and no merged change for a year, one maintainer who has stopped answering, few users, or a name that looks like a more popular library's. Say what the user should check for themselves. An old last release alone isn't a fault; some small libraries are finished.
- Write `not found` for anything you couldn't look up. Don't guess.

The same rules apply to replacing a library or moving to a new major version. Removing one that is no longer used also needs a yes.
