#!/usr/bin/env bash
# Keeps CHANGELOG.md in step with the commits.
#   changelog.sh update          add commits made since the last run to Unreleased; your edits stay
#   changelog.sh release X.Y.Z   turn Unreleased into that version, dated today
#   changelog.sh reopen X.Y.Z H  undo "release" for a version that was not published; H is its last commit
#   changelog.sh notes           print the newest released section
#   changelog.sh check           fail if the newest version here is not the newest git tag
set -euo pipefail
FILE=CHANGELOG.md
[ -f "$FILE" ] || { echo "No $FILE here." >&2; exit 1; }
last_tag() { "$(dirname "$0")/last-tag.sh"; }
newest() { sed -n 's/^## \[\([0-9][^]]*\)\].*/\1/p' "$FILE" | head -n 1; }

update() {
  local from hash subject type scope text heading tmp count=0
  grep -q '^## \[Unreleased\]' "$FILE" || { echo "$FILE has no [Unreleased] section." >&2; exit 1; }
  from="$(sed -n 's/^<!-- commits up to \([0-9a-f]*\) -->$/\1/p' "$FILE" | head -n 1)"
  if [ -n "$from" ] && ! git merge-base --is-ancestor "$from" HEAD 2>/dev/null; then
    echo "Note: history was rewritten, so this starts from the last tag. Check for repeats." >&2
    from=""
  fi
  if [ -z "$from" ] && [ -n "$(newest)" ] && ! git rev-parse --verify --quiet "refs/tags/v$(newest)" >/dev/null; then
    from="$(git log -1 --format=%h --grep="^chore: prepare v$(newest)\$")"     # prepared, not published yet
  fi
  [ -n "$from" ] || from="$(last_tag)"
  tmp="$(mktemp -d)"; : > "$tmp/new"
  while IFS=$'\t' read -r hash subject; do
    [ -n "$hash" ] || continue
    type="$(printf '%s\n' "$subject" | sed -nE 's/^([a-z]+)(\([^)]*\))?(!?): .*/\1\3/p')"
    [ -n "$type" ] || continue
    scope="$(printf '%s\n' "$subject" | sed -nE 's/^[a-z]+\(([^)]*)\)!?: .*/\1/p')"
    text="$(printf '%s\n' "$subject" | sed -E 's/^[a-z]+(\([^)]*\))?!?: +//')"
    text="$(printf '%s' "$text" | cut -c1 | tr '[:lower:]' '[:upper:]')${text#?}"
    if git log -1 --format=%b "$hash" | grep '^BREAKING CHANGE:' >/dev/null; then type="${type%!}!"; fi
    case "$type" in
      *!)   heading=Changed; text="**Breaking${scope:+ ($scope)}:** $text"; scope="" ;;
      feat) heading=Added ;;
      fix)  heading=Fixed ;;
      docs) heading=Documentation ;;
      *)    continue ;;
    esac
    text="${scope:+**$scope:** }$text"
    grep -qxF -- "- $text" "$FILE" && continue
    printf '%s\t%s\n' "$heading" "$text" >> "$tmp/new"; count=$((count + 1))
  done < <(git log --no-merges --reverse --format='%h%x09%s' ${from:+"$from.."}HEAD)

  awk -F '\t' -v head="$(git rev-parse --short=12 HEAD)" '
    function show(h) { if (body[h] != "" && !(h in shown)) {
      printf "\n%s%s", (h == "" ? "" : "### " h "\n"), body[h]; shown[h] = 1 } }
    function flush(  i) {
      print "<!-- commits up to " head " -->"
      show(""); show("Added"); show("Changed"); show("Fixed"); show("Documentation")
      for (i = 1; i <= n; i++) show(order[i])
      inside = 0 }
    NR == FNR && FILENAME != "CHANGELOG.md" { add[$1] = add[$1] "- " $2 "\n"; next }
    /^## \[Unreleased\]/ { print; inside = 1; cur = ""; next }
    inside && /^## / { merge(); flush(); print ""; print; next }
    inside && /^<!-- commits up to / { next }
    inside && /^### / { cur = substr($0, 5); order[++n] = cur; next }
    inside { if ($0 != "") body[cur] = body[cur] $0 "\n"; next }
    { print }
    function merge(  h) { for (h in add) body[h] = body[h] add[h] }
    END { if (inside) { merge(); flush() } }
  ' "$tmp/new" "$FILE" > "$tmp/out"
  cat "$tmp/out" > "$FILE"; rm -rf "$tmp"
  echo "Added $count new line(s) to $FILE."
}

release() {
  local version="${1:-}" tmp
  [[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "Usage: changelog.sh release X.Y.Z" >&2; exit 1; }
  grep -qF "## [$version]" "$FILE" && { echo "$version is already in $FILE." >&2; exit 1; }
  awk '/^## \[Unreleased\]/ {on = 1; next} /^## / {on = 0} on && /^- / {found = 1} END {exit !found}' "$FILE" ||
    { echo "Nothing under Unreleased to release." >&2; exit 1; }
  tmp="$(mktemp)"
  awk -v title="## [$version] - $(date +%Y-%m-%d)" '
    /^<!-- commits up to / { next }
    { print } /^## \[Unreleased\]/ { print ""; print title }' "$FILE" > "$tmp"
  cat "$tmp" > "$FILE"; rm -f "$tmp"
  echo "Unreleased is now $version."
}

reopen() {
  local tmp; tmp="$(mktemp)"
  awk -v version="$1" -v hash="$(git rev-parse --short=12 "$2")" -v marked="$(grep -c '^<!-- commits up to ' "$FILE" || true)" '
    index($0, "## [" version "]") == 1 { next }
    { print } /^## \[Unreleased\]/ && marked == 0 { print "<!-- commits up to " hash " -->" }' "$FILE" > "$tmp"
  cat "$tmp" > "$FILE"; rm -f "$tmp"
}

notes() {
  [ -n "$(newest)" ] || { echo "No release yet." >&2; exit 1; }
  awk '/^## \[[0-9]/ {if (n++) exit} n' "$FILE"
}

check() {
  local tag; tag="$(last_tag)"
  [ "$(newest)" = "${tag#v}" ] && return 0
  echo "Mismatch: $FILE says ${tag:+v}$(newest | grep . || echo 'no release yet'), the newest git tag is ${tag:-missing}." >&2
  return 1
}

case "${1:-}" in
  update|notes|check) "$1" ;;
  release) release "${2:-}" ;;
  reopen) reopen "$2" "$3" ;;
  *) sed -n '3,7p' "$0" >&2; exit 1 ;;
esac
