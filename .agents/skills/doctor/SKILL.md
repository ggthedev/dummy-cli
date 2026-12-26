---
name: doctor
description: Check that this machine has everything the project needs - tools, versions, the commit check and the commit author. Use when the user asks to check the setup or environment, after cloning a project, or when a command fails because something is missing. Installs nothing.
---

# Doctor

1. Run `make doctor`.
2. If all is good, say so in one line.
3. In a Flutter project, also run `flutter doctor`. It checks Xcode and the Android tools, which `make doctor` doesn't. Report only what matters for this project's platforms.
4. Otherwise go through each problem: what is wrong, what won't work without it, and what version is needed.

| It says | It means |
|---|---|
| `MISSING` | The tool isn't installed, or isn't on the PATH. Check the second before saying the first. |
| `TOO OLD` | It is installed, but older than the project needs. |
| `UNKNOWN` | It is there, but its version couldn't be read. Run it yourself to find out. |
| `OFF` | The commit checks aren't active. `make hooks` turns them on. |
| `note` | Optional, and not a problem. The handoff reminder needs direnv and `direnv allow` in this folder. |

## Rules

- **Never install, update or remove anything.** The user chooses between Homebrew, mise, MacPorts and others, and may have a reason not to use one. Give an install command only if they ask, and ask which of these they use.
- Running `make hooks` is fine if the user agrees; it changes only this project.
- Never set the commit author yourself. Ask the user for the name and email.
- If a tool the project uses isn't checked, or a minimum version is wrong, tell the user. The list comes from the blueprint's `rules.yaml`.
