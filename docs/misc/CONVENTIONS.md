# dummy-cli: code conventions

The rules for writing code here, in short, so nobody has to look them up. Read the part for your language before writing code. `make fmt` and `make lint` take care of the layout, so it isn't described here.

This file comes from the blueprint. Rules that only apply to this project go in `AGENTS.md`, in the last section, and those win.

## Go

Follows Effective Go and the Go team's own review comments. Checked on 2026-12-26 against the pages listed below.

**The main idea:** plain and short. Code should look like all other Go code.

### Names

| What | How | Example |
|---|---|---|
| Packages | one short lowercase word, never `util` or `common` | `invoice` |
| Seen outside the package | starts with a capital | `ParseDate` |
| Only used inside the package | starts with a small letter | `parseDate` |
| Acronyms | all one case | `userID`, `ServeHTTP` |
| Short-lived variables | short | `i`, `buf` |
| Everything used further away | descriptive | `retryLimit` |
| Receivers | one or two letters, always the same, never `self` | `func (s *Store)` |
| Interfaces with one method | ends in -er | `Reader` |
| Files | lowercase | `invoice_store.go` |

- Don't repeat the package name: `invoice.Store`, not `invoice.InvoiceStore`.
- No `Get` in front of a method that simply returns something: `Name()`.
- No underscores in names, except in file and test names.

### Errors

- Check every error. Never throw one away with `_`.
- Handle the error first and return, so the normal path isn't indented.
- Add what you were doing: `fmt.Errorf("read config: %w", err)`. Small first letter, no full stop.
- `panic` only when the program can't go on.

### Structure

- Programs go in `cmd/<name>/main.go`, and stay small. The code goes in `internal/`. In a library, the package that others import goes at the top level.
- Return concrete types. Define an interface where it is used, not where it is implemented.
- `context.Context` is always the first parameter, and is never stored in a struct.
- Prefer functions that finish before they return. If you start a goroutine, make clear how it ends.

### Comments

Full sentences that start with the name, as the `code-comments` skill describes. `make docs` prints them; `go doc -http` shows them in the browser.

### Tests

The `testing` package, in `_test.go` files next to the code. Use a table of cases when several tests differ only in their values. A failure says what went in, what came out and what was expected.

### Sources

- https://go.dev/doc/effective_go
- https://go.dev/wiki/CodeReviewComments
- https://go.dev/doc/modules/layout

Effective Go is from 2009 and is no longer updated. Where it is silent, the review comments decide.
