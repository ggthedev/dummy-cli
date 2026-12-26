---
name: package
description: Pack a macOS app or command-line tool so people can install it from outside the App Store - a signed disk image (.dmg) or installer (.pkg) that Apple has checked. Use only when the user asks to package, make a DMG or PKG, or give the program to other people. Never part of a normal release.
---

# Package for macOS

The last step, and only when the user asks. It needs a Mac.

| What | Best form | What people do |
|---|---|---|
| An app | `.dmg` | open it and drag the app to Applications |
| A command-line tool | `.pkg` | double-click; it goes into `/usr/local/bin` |

The other form is possible with `KIND=dmg` or `KIND=pkg`.

## Before the first time

These are set up once on a Mac. Check them and tell the user what is missing. The user does these steps; you can't.

1. **Two certificates.** `security find-identity -v` must list both `Developer ID Application` and `Developer ID Installer`. The certificates used for the App Store and for iOS are different ones and don't work here. The account holder makes them in Xcode, under Settings, Accounts, Manage Certificates.
2. **A saved login for Apple's checking service.** The user runs `xcrun notarytool store-credentials notary` and answers its questions. It asks for an app-specific password from account.apple.com and keeps it in the keychain.

**Never ask for a password, key or certificate, and never write one into a file or a command.** If the user offers one, say that you don't need it.

## Steps

1. **Choose the version.** Pack a released version: check out its tag, with nothing uncommitted. Otherwise the file is marked `dev`; say so.
2. **Build.** A command-line tool is built by `make package` itself. An app is best exported from Xcode for Developer ID distribution; then give its path.
3. **Which Macs?** The script prints what the program runs on. `arm64` is Apple silicon, `x86_64` is Intel. If one is missing, ask the user whether that matters.
4. **Pack.** `make package`, or `make package APP=path/My.app`. It signs, sends the file to Apple, waits, and checks the result. Usually a few minutes.
5. **If Apple rejects it,** read the reasons in the list. Fix the cause in the project, not in the finished app, and start again. Common ones: a part inside isn't signed, or the app was built for debugging.
6. **Try it** on another Mac, or at least a new user account, before giving it to anyone: a first install, an update over an older version, and without internet.
7. **Report** the file in `dist/`, its size and checksum, which Macs it runs on, and what you didn't test.

## Rules

- Don't upload or send the file anywhere unless the user asks. To add it to a release on GitHub: `gh release upload vX.Y.Z dist/<file>` and its `.sha256`.
- `UNSIGNED=1` is only for trying it on the same Mac. Never give such a file to people, and never suggest that they switch off macOS protection.
- A `.pkg` can't remove itself. Put this in the README: `sudo rm /usr/local/bin/<name>` and `sudo pkgutil --forget <identifier>.pkg`.
- The App Store, TestFlight and Google Play are something else. This skill doesn't cover them.
