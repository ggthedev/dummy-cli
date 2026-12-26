---
name: code-comments
description: Keep the documentation comments on functions and methods complete and correct, so reference docs can be generated from the code. Use when code has been added or changed, before a pull request, or when the user asks to add, update or check code comments.
---

# Code comments

Every function and method, public or private, has a comment that says what goes in, what comes out and how it works. The reference documentation is generated from these comments, so nothing is written twice.

## What each comment says

1. **Purpose:** one sentence on what it does for the caller.
2. **Inputs:** each parameter, what it means, and any limit such as "must not be empty".
3. **Output:** what is returned, and what an empty or missing result means.
4. **Errors:** when it fails and how the caller finds out.
5. **Logic:** the approach in one to three sentences, and why it was chosen if that isn't obvious.

Leave out a part that doesn't exist: no "Inputs: none". A very simple function needs one sentence.

## Do not write which functions it calls

That goes out of date as soon as someone changes a call. Call graphs are generated from the code instead.

## Steps

1. Find what changed: `git diff --name-only $(git merge-base HEAD origin/develop)`, plus uncommitted files. For a full check, go through every source file.
2. Read each changed function in full, then compare the comment with what the code does now. If they disagree, the code is right and the comment is corrected.
3. If the code itself looks wrong, don't change it and don't describe the bug as intended. Tell the user.
4. Add missing comments in the language's own format, below.
5. Change comments only. Check with `git diff` that no code line changed, then run `make ci`.
6. Leave the changes uncommitted, and follow the `commit` skill when the user asks. Comments belong in the same commit as the code they describe. If they are the only change, use `chore: update code comments`, so the changelog isn't filled with them.

Leave generated files, third-party code and tests alone. A test only needs a comment when its name doesn't explain it.

## Format for each language

**Swift** (DocC)
```swift
/// Adds up the price of every item in the cart.
///
/// Works in whole paise, because decimals would drift by a paisa on long carts.
/// - Parameter items: The items to add up. An empty list is allowed.
/// - Returns: The total in paise, or 0 for an empty list.
/// - Throws: `CartError.negativePrice` if any price is below zero.
```

**Go** (go doc): plain sentences starting with the function's name, no tags
```go
// Total adds up the price of items, in paise. It returns 0 for an empty slice
// and ErrNegativePrice if any price is below zero.
//
// It works in whole paise, because decimals would drift on long carts.
```

**Rust** (rustdoc)
```rust
/// Adds up the price of `items`, in paise. Returns 0 for an empty slice.
///
/// Works in whole paise, because decimals would drift on long carts.
///
/// # Errors
///
/// Returns `CartError::NegativePrice` if any price is below zero.
```

**C, C++ and Objective-C** (Doxygen): in the header if there is one, otherwise above the function
```c
/**
 * @brief Adds up the price of every item.
 *
 * Works in whole paise, because decimals would drift on long carts.
 *
 * @param items  The items to add up. May be NULL only if count is 0.
 * @param count  How many items there are.
 * @return The total in paise, or -1 if any price is below zero.
 */
```

**Python** (docstring)
```python
"""Add up the price of every item, in paise.

Works in whole paise, because decimals would drift on long carts.

Args:
    items: The items to add up. An empty list is allowed.

Returns:
    The total in paise, or 0 for an empty list.

Raises:
    ValueError: If any price is below zero.
"""
```

**Dart** (dart doc): plain sentences without tags, names in square brackets
```dart
/// Adds up the price of all [items], in paise.
///
/// Returns 0 for an empty list. Throws a [CartException] if any price is
/// below zero. Works in whole paise, because decimals would drift on long carts.
```

## Report

Say how many functions were checked, added and corrected, and list any code that looked wrong.
