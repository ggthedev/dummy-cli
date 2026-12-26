---
name: accessibility
description: Make every screen usable with VoiceOver, TalkBack, the keyboard and large text - add accessibility labels and names for UI automation to the elements, in code or as a checklist for storyboards, and check them. Use whenever a screen or a control was added or changed, before that screen counts as done, when the user asks, and over all screens at a release. Only for projects with a user interface.
---

# Accessibility

People who can't see the screen hear it instead: VoiceOver on Apple devices, TalkBack on Android. They only hear what the app tells them. A button with just a picture says "button" and nothing more, unless it has a label.

UI automation needs something similar: a way to find each element. So every element gets **two things:**

| | For | Read aloud | Changes with the language |
|---|---|---|---|
| **Label:** "Delete invoice" | people | yes | yes |
| **Name for tests:** `invoice.delete` | UI automation | never | never |

Don't let a test look for a label. It would break when a text is improved or translated.

**Who does it:** in SwiftUI and Flutter the labels are part of the code, so the agent that builds the screen adds them, before saying that the screen is done. The tests in the last part belong to the testing agent, as the `write-tests` skill describes.

## Steps

1. **List the elements** of each screen that was added or changed: buttons, pictures, fields, switches, lists, charts, and anything home-made that can be clicked or tapped. At a release, take every screen.
2. **Check each one** against the table below, and add what is missing: the label, and the name for tests. In SwiftUI and Flutter, put them straight into the code. For other Mac and iOS screens, make the list described below. Give a name to everything people can use, and to every text a test has to read.
3. **Read the screen in order,** as VoiceOver would: the labels only, from the first to the last. Does it make sense without seeing it? Are parts that belong together read as one?
4. **Check the rest:** keyboard, text size, contrast and movement, below.
5. Run `make ci`. Then report.

**In an app that already exists,** the first run goes through all screens, one screen at a time. Running it again is safe: it only adds what is missing. Keep the labels and names that are there. If one is wrong, propose a better one; changing a name breaks the tests that use it.

## What each element needs

| Element | What to do |
|---|---|
| Button or link with text | Nothing; its text is read. |
| Button with only a picture | A label that says what it does: "Delete invoice", not "trash" or "button". |
| Picture that tells something | A label that says what it shows. |
| Picture for decoration | Hide it. |
| Field | A label that stays when the field is filled in. A placeholder is not a label. |
| Something with a state or value | The label says what it is, the value says how it stands: "Volume", "60 percent". |
| Home-made control | A label, what kind of thing it is, its value, and an action that works without the mouse or a gesture. |
| Several texts that belong together | Join them, so a row in a list is one stop and not five. |
| Something that changes by itself | Announce it, if people need to know. |
| Error | Say it in words, next to the field. Never only in red. |

**A good label** is short, starts with the important word, leaves out the kind of element ("button" is added by itself), and is in the user's language, translated like all other text. Never repeat what is already read, and don't make up what a picture shows; ask.

## Where it goes in the code

| | Label | Value | Hide | Join | Name for tests |
|---|---|---|---|---|---|
| **SwiftUI** | `.accessibilityLabel` | `.accessibilityValue` | `.accessibilityHidden(true)` | `.accessibilityElement(children: .combine)` | `.accessibilityIdentifier` |
| **AppKit** | `setAccessibilityLabel` | `setAccessibilityValue` | `setAccessibilityElement(false)` | the parent is the element | `setAccessibilityIdentifier` |
| **UIKit** | `accessibilityLabel` | `accessibilityValue` | `isAccessibilityElement = false` | the parent is the element | `accessibilityIdentifier` |
| **Flutter** | `semanticLabel`, `tooltip` or `Semantics(label:)` | `Semantics(value:)` | `ExcludeSemantics` | `MergeSemantics` | `Semantics(identifier:)` |

- Prefer the system's own controls. They bring most of this with them.
- In SwiftUI, `Label("Delete", systemImage: "trash")` with `.labelStyle(.iconOnly)` shows only the picture but keeps the text for VoiceOver.
- A name for tests is the screen, then the element: `invoice.delete`. In a list, each row adds something that stays the same, such as the number of the invoice, never its position: `invoice.row.1042`.
- Look at how the screen is made before you start. One app can mix SwiftUI, code and Interface Builder.

### Mac and iOS screens without SwiftUI: a list for the user

For storyboards, xib files, and AppKit or UIKit screens written in code, **don't change the files.** Make a list, and the user fills in the labels and names by hand.

1. Run `make accessibility`. It reads every storyboard and xib, changes none of them, and lists the elements in `docs/misc/accessibility.json`.
2. Fill in `proposed` for the label and the name of each entry that has none. Look at `shows`, `used_as` and the code behind the screen to find out what the element does. If you can't tell, leave it empty and ask.
   - A label is only needed where `needs_label` is true. Propose one elsewhere only if the text on the element isn't clear by itself.
   - Decoration gets `"-"` for both.
   - Change nothing else in the file, and no proposal the user has edited.
3. For screens written in code, add entries of your own in the same form, with `"source": "code"`, `"line"` instead of `"object_id"`, and what is there `now`. Keep those up to date yourself.
4. Run `make accessibility` again. It turns the proposals into a checklist, `docs/misc/ACCESSIBILITY.md`, with one table for each screen. It also reports names that are used twice.
5. Tell the user that the checklist is ready and how many are to do. The checklist says where to click in Xcode.
6. When the user has filled some in, run it again. It ticks off what is done and shows where the app differs from the proposal, such as a typing mistake. If the user chose something else on purpose, take that over as the proposal.

Rows of a table, and everything whose text changes while the app runs, need their label and name in code. Say so in the list.

## The rest

- **Keyboard:** on a Mac, everything can be reached and used with the keyboard alone, in a sensible order. Whatever a gesture does, a button or menu does too.
- **Size of controls:** at least 20 by 20 points on a Mac, better 28. On an iPhone at least 28, better 44. On Android 48.
- **Text:** use the system's text styles, so text grows with the user's setting. Nothing may be cut off.
- **Contrast:** at least 4.5 to 1 for normal text and 3 to 1 for large or bold text, in light and in dark.
- **Color** is never the only sign of something.
- **Movement:** less of it when the user has switched on Reduce Motion.

## Checks that run by themselves

The testing agent adds one for every screen. They need no extra library.

**Swift and Objective-C apps,** in a UI test:
```swift
func testInvoiceScreenIsAccessible() throws {
  let app = XCUIApplication()
  app.launch()
  try app.performAccessibilityAudit()
}
```

**Flutter,** in a widget test:
```dart
testWidgets('invoice screen is accessible', (tester) async {
  final handle = tester.ensureSemantics();
  await tester.pumpWidget(const MaterialApp(home: InvoiceScreen()));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
  handle.dispose();
});
```

Don't switch off a check to make it pass without the user's yes.

These find a missing label, but not a wrong or useless one. **Only a person can tell whether a screen really works by ear.** Say so, and give the user a short list of what to try with VoiceOver (Command-F5 on a Mac) before a release.

## Report

Which screens were checked, what was added or corrected, what you were unsure about, and what the user should try with VoiceOver.
