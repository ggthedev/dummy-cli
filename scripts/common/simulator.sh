#!/bin/sh
# Prints the name of the newest iPhone simulator on this Mac, for tests of iOS apps.
# To use another one: make test SIMULATOR="iPhone Air"
xcrun simctl list devices available 2>/dev/null | sed -n 's/^ *\(iPhone[^(]*[^ (]\) (.*/\1/p' | tail -n 1
