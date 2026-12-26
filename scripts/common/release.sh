#!/usr/bin/env bash
# The release, in three parts. You merge between the first and the last.
#   release.sh prepare   (make release)  version + changelog into develop, then a pull request into main
#   release.sh check     (pipeline)      a pull request into main must not contain work the changelog,
#                                        docs or comments check missed
#   release.sh publish   (pipeline)      after the merge: test, build, tag and publish
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
say() { printf '\n==> %s\n' "$*"; }
die() { echo "Stopped: $*" >&2; exit 1; }
newest() { sed -n 's/^## \[\([0-9][^]]*\)\].*/\1/p' CHANGELOG.md | head -n 1; }
tagged() { git rev-parse --verify --quiet "refs/tags/v$1" >/dev/null; }
section_commit() { git log -1 --format=%h --grep="^chore: prepare v$1\$"; }

# Code files changed since the docs, comments and tests were last checked. Documents don't count.
unchecked() {
  local last; last="$(git log -1 --format=%h --grep='^Docs-checked: yes$')"
  if [ -z "$last" ]; then echo "  the docs, comments and tests have never been checked"
  else git diff --name-only "$last" HEAD -- . ':!docs' ':!*.md' | sed 's/^/  /'; fi
}

# Commits since $1 that belong in the changelog.
missing_since() {
  git log --no-merges --format='%h%x09%s' "$1..HEAD" | while IFS=$'\t' read -r hash subject; do
    if printf '%s\n' "$subject" | grep -qE '^((feat|fix|docs)(\([^)]*\))?|[a-z]+(\([^)]*\))?!): ' ||
       git log -1 --format=%b "$hash" | grep '^BREAKING CHANGE:' >/dev/null; then echo "  $hash $subject"; fi
  done
}

# Writes the version into Cargo.toml, pyproject.toml, CMakeLists.txt, pubspec.yaml or an
# Xcode project. Apps also have a build number, in pubspec.yaml after the "+". App stores want it to go
# up every time, so it does whenever the version changes.
set_version() {
  local file="$1" version="$2" tmp; tmp="$(mktemp)"
  case "$(basename "$file")" in
    Cargo.toml|pyproject.toml)
      awk -v v="$version" '/^\[/ {on = ($0 ~ /^\[(package|project|workspace\.package)\]/)}
        on && !done && /^version[ \t]*=/ {sub(/"[^"]*"/, "\"" v "\""); done = 1} {print} END {exit !done}' "$file" > "$tmp" ;;
    CMakeLists.txt)
      awk -v v="$version" 'tolower($0) ~ /^[ \t]*project[ \t]*\(/ {on = 1}
        on && !done && /VERSION[ \t]+[0-9.]+/ {sub(/VERSION[ \t]+[0-9.]+/, "VERSION " v); done = 1} {print} END {exit !done}' "$file" > "$tmp" ;;
    pubspec.yaml)
      awk -v v="$version" '!done && /^version:/ {split($2, a, "+"); n = a[2] + 0; if (a[1] != v) n++
        print "version: " v "+" n; done = 1; next} {print} END {exit !done}' "$file" > "$tmp" ;;
    *.pbxproj)
      awk -v v="$version" '/MARKETING_VERSION = / {sub(/= [^;]*;/, "= " v ";"); done = 1}
        /CURRENT_PROJECT_VERSION = [0-9]+;/ {n = $3 + 0; sub(/= [0-9]+;/, "= " n + 1 ";")} {print} END {exit !done}' "$file" > "$tmp" ;;
    *) rm -f "$tmp"; die "don't know how to set the version in $file" ;;
  esac || { rm -f "$tmp"; die "found no version line in $file"; }
  cat "$tmp" > "$file"; rm -f "$tmp"
  case "$(basename "$file")" in
    Cargo.toml) [ ! -f "$(dirname "$file")/Cargo.lock" ] || (cd "$(dirname "$file")" && cargo update --workspace --offline --quiet) ;;
    pyproject.toml) [ ! -f "$(dirname "$file")/uv.lock" ] || (cd "$(dirname "$file")" && uv lock --quiet) ;;
  esac
}

wait_for_checks() {
  local url="$1" out rc tries=0
  while :; do
    rc=0; out="$(gh pr checks "$url" 2>&1)" || rc=$?
    [ $rc = 0 ] && return 0
    if printf '%s' "$out" | grep -q 'no checks reported'; then
      tries=$((tries + 1)); [ $tries -le 18 ] || die "the checks never started: $url"
    elif [ $rc != 8 ]; then echo "$out" >&2; die "a check failed: $url"; fi
    sleep "${RELEASE_POLL:-10}"
  done
}

need_docs() {
  echo "Stopped: the engineering docs, code comments and tests have not been checked for this release." >&2
  echo "Ask your AI tool to make the release. It checks them first, then runs this for you." >&2
  exit 1
}

prepare() {
  command -v gh >/dev/null || die "the GitHub command line tool (gh) is not installed"
  [ "$(git rev-parse --abbrev-ref HEAD)" = develop ] || die "switch to develop first"
  local dirty; dirty="$(git status --porcelain)"
  [ -z "$dirty" ] || [ "${DOCS:-}" = checked ] || die "you have uncommitted changes"
  git fetch --quiet --tags origin
  [ "$(git rev-parse HEAD)" = "$(git rev-parse origin/develop)" ] || die "develop and origin/develop differ; pull or push first"

  local current since version branch url
  current="$(newest)"
  if [ -n "$current" ] && ! tagged "$current"; then
    since="$(section_commit "$current")"
    if [ -z "$dirty$(missing_since "$since")$(unchecked)" ]; then
      say "$current is already prepared."; open_release "$current"; return
    fi
    [ "${DOCS:-}" = checked ] || need_docs
    say "Something changed after $current was prepared, so it is prepared again."
    "$HERE/changelog.sh" reopen "$current" "$since"
  fi
  eval "$("$HERE/semver.sh" --output-env)"
  if [ "$SHOULD_RELEASE" != true ]; then
    git checkout --quiet -- CHANGELOG.md
    die "nothing to release: no features, fixes or breaking changes since the last one"
  fi
  [ "${DOCS:-}" = checked ] || need_docs
  version="$NEXT_VERSION"; branch="chore/prepare-v$version"
  say "Preparing $version (last release: $CURRENT_VERSION)"
  git checkout --quiet -B "$branch"
  trap 'git checkout --quiet --force develop' EXIT     # whatever happens, end on develop
  if [ -n "$dirty" ]; then
    say "Including these changes from the docs, comments and tests check:"; git status --short
    git add -A; git commit --quiet -m "chore: update docs, code comments and tests"
  fi
  "$HERE/changelog.sh" update
  "$HERE/changelog.sh" release "$version"
  for file in ${VERSION_FILES:-}; do set_version "$file" "$version"; done
  if [ -t 0 ] && [ -t 1 ]; then
    "$HERE/changelog.sh" notes
    printf '\nEdit the wording now? [y/N] '; read -r answer
    case "$answer" in y|Y|yes) ${EDITOR:-vi} CHANGELOG.md ;; esac
  fi
  git commit --quiet --allow-empty -am "chore: prepare v$version" -m "Docs-checked: yes"
  git push --quiet --force -u origin "$branch"
  url="$(gh pr create --base develop --head "$branch" --title "chore: prepare v$version" --body "Version and changelog for $version." | tail -n 1)"
  say "Waiting for the checks on $url"
  wait_for_checks "$url"
  gh pr merge "$url" --merge --delete-branch
  git checkout --quiet develop; git pull --quiet --ff-only origin develop
  git branch --quiet -D "$branch" 2>/dev/null || true
  open_release "$version"
}

open_release() {
  local version="$1" url
  url="$(gh pr list --base main --head develop --state open --json url --jq '.[0].url // empty')"
  if [ -n "$url" ]; then
    gh pr edit "$url" --title "chore: release v$version" --body "$("$HERE/changelog.sh" notes)" >/dev/null
  else
    url="$(gh pr create --base main --head develop --title "chore: release v$version" --body "$("$HERE/changelog.sh" notes)" | tail -n 1)"
  fi
  say "Ready for you: $url"
  echo "Read it, then merge it. Merging is your approval; the rest is automatic."
}

check() {
  local version missing; version="$(newest)"
  [ -n "$version" ] || die "CHANGELOG.md has no version yet; run make release"
  if tagged "$version"; then missing="$(missing_since "$("$HERE/last-tag.sh")")"
  else missing="$(missing_since "$(section_commit "$version")")"; fi
  [ -z "$missing" ] || { echo "$missing"; die "these are not in the changelog yet; run make release again"; }
  missing="$(unchecked)"
  [ -z "$missing" ] || { echo "$missing"; die "this changed after the docs, comments and tests were checked; ask your AI tool to make the release again"; }
  echo "The changelog, docs, comments and tests cover everything."
}

publish() {
  local version notes; version="$(newest)"
  if [ -z "$version" ] || tagged "$version"; then echo "Nothing to release."; return; fi
  say "Releasing $version"
  make ci
  make dist
  notes="$(mktemp)"; "$HERE/changelog.sh" notes | sed 1d > "$notes"
  shopt -s nullglob
  gh release create "v$version" --target "$(git rev-parse HEAD)" --title "v$version" --notes-file "$notes" dist/*
  rm -f "$notes"
  say "Published v$version"
}

case "${1:-}" in
  prepare|check|publish) "$1" ;;
  *) sed -n '3,6p' "$0" >&2; exit 1 ;;
esac
