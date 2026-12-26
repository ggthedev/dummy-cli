#!/usr/bin/env bash
# Prints the newest release tag this branch already contains, or nothing.
# Releases are merge commits on main, so on develop the tag itself is not in the
# history. What counts is that the released work (the merge's second parent) is.
set -euo pipefail
git tag --list 'v[0-9]*.[0-9]*.[0-9]*' --sort=-v:refname | while read -r tag; do
  if git merge-base --is-ancestor "$tag^{commit}" HEAD 2>/dev/null ||
     { git rev-parse --verify --quiet "$tag^2" >/dev/null && git merge-base --is-ancestor "$tag^2" HEAD; }; then
    echo "$tag"; break
  fi
done
