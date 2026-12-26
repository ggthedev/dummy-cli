---
name: write-tests
description: Write and update tests, separately from the code. Use before new core logic is coded (test first), after a screen works, when a bug is being fixed, when the user asks for tests, and at every release to find code without tests. The one who writes the tests never changes the code.
---

# Write tests

## Two roles, never mixed

| | May change | May never change |
|---|---|---|
| **Coding agent** | the code | a test, a snapshot, or the settings of the tests |
| **Testing agent** | the tests | the code |

So nobody can weaken a test to make the code pass, or adjust the code to suit a test. The main agent gives the two jobs to two different helpers, such as `code-cart` and `tests-cart`. For a small change the main agent may write the code itself; the tests still go to a helper. If your tool has no helpers, do one role at a time, say which one you are in, and don't touch the other's files.

When one needs something from the other, it reports what and why to the main agent.

## Core logic and command-line tools: test first

One small piece of behaviour at a time:

1. **Coding agent:** writes only the outline of the function or type, as described in `docs/design/LLD.md`, with nothing in it yet, so that a test can be built against it.
2. **Testing agent:** writes one test from `REQUIREMENTS.md` and `LLD.md`, not from the code. Runs it. It must fail, and for the right reason: the behaviour is missing, not a typing mistake.
3. **Coding agent:** writes just enough code to make it pass. All other tests must still pass.
4. **Coding agent:** tidies up while everything keeps passing.
5. Next piece.

If the requirement isn't clear enough to write a test from, stop and ask the user. That is a gap in the requirements.

Commit a test together with the code that makes it pass, never while it fails.

## Screens: test after

Wait until the screen works and the user is happy with it. Then the testing agent adds:

- **Behaviour:** what happens when someone taps, types or scrolls, and what is shown while loading, when empty and when something fails.
- **Snapshots:** a saved picture of each important state. A snapshot that no longer matches is a question for the user, not a reason to save a new one. Show the old and the new, and update it only after a yes.
- **Accessibility:** the check for each screen from the `accessibility` skill.
- **The whole app:** a few tests of the most important things users do from start to end. They find elements by their name for tests, never by the text on them.

Tests that drive the whole app are slow and need a Mac or a device. `make ui-test` runs them, on the user's own machine: when a screen changed, and before every release. They are not part of `make ci`.

Logic behind a screen, such as a view model, is core logic: test first.

## Bugs

First a test that shows the bug and fails. Then the fix. The test stays, so the bug can't come back.

## When behaviour changes on purpose

Old tests will fail, and that is right. The coding agent reports which ones and leaves them alone. The testing agent updates them. If a requirement changed, the user has to say yes to that first. Never delete a test or switch it off without a yes.

## At a release, or when asked to check

1. Run `make coverage` and look for logic that no test reaches. The percentage itself is not the goal.
2. In an app, run `make ui-test`.
3. Compare the tests with `REQUIREMENTS.md`: each requirement has at least one test. List those that don't.
4. Write the missing tests for core logic. For the rest, tell the user.
5. If a new test shows a bug, keep the test, don't touch the code, and tell the user before anything is released.

## A good test

- Its name says what is expected: `total is zero for an empty cart`.
- It checks one thing, through the public side, not how the inside works.
- It covers the edges: nothing, one, many, the largest, wrong input, and failure.
- It gives the same result every time: no real network, clock, random numbers or waiting for a fixed time. Pass those in, and use small fakes.
- It doesn't depend on other tests.

| Language | Framework |
|---|---|
| Swift | Swift Testing; for apps also XCUITest, and SnapshotTesting for pictures of screens |
| Objective-C | XCTest; for apps the same two as Swift |
| Go | `testing` |
| Rust | built-in tests |
| Python | pytest |
| Dart, Flutter | `flutter_test`: unit, widget and golden tests; `integration_test` for the whole app |
| C, C++ | small programs with `assert`, run by CTest |

SnapshotTesting is `https://github.com/pointfreeco/swift-snapshot-testing`. The user has approved it for the tests of every Mac and iOS app; add it to the test target only, never to the app. Always make and compare the pictures on the same kind of simulator and the same system version, or they won't match.

Anything else is a new library: use the `add-library` skill.

## Report

How many tests were added or changed, what they cover, any bug they showed, and what is still untested and why.
