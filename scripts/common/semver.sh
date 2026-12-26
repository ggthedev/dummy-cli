#!/usr/bin/env bash
set -euo pipefail

OUTPUT_ENV=false

for arg in "$@"; do
  case "$arg" in
    --dry-run) ;;   # the default: only prints
    --output-env) OUTPUT_ENV=true ;;
  esac
done

LAST_TAG="$("$(dirname "$0")/last-tag.sh")"
if [ -n "$LAST_TAG" ]; then
  CURRENT_VER="${LAST_TAG#v}"
  RANGE="${LAST_TAG}..HEAD"
else
  CURRENT_VER="0.0.0"
  RANGE="HEAD"
fi

IFS='.' read -r MAJOR MINOR PATCH <<< "${CURRENT_VER%%-*}"
MAJOR="${MAJOR:-0}"
MINOR="${MINOR:-1}"
PATCH="${PATCH:-0}"

BUMP="none"
# First lines decide; from the longer text only a "BREAKING CHANGE:" line counts.
COMMITS="$(git log --no-merges "$RANGE" --pretty=format:'%s' 2>/dev/null; echo; git log --no-merges "$RANGE" --pretty=format:'%b' 2>/dev/null | grep '^BREAKING CHANGE:' || true)"

if [ -n "$COMMITS" ]; then
  while IFS= read -r line; do
    if echo "$line" | grep -qE '(^BREAKING CHANGE:|^[a-z]+(\([^)]+\))?!:)'; then
      BUMP="major"
      break
    elif echo "$line" | grep -qE '^feat(\([^)]+\))?:'; then
      [ "$BUMP" != "major" ] && BUMP="minor"
    elif echo "$line" | grep -qE '^fix(\([^)]+\))?:'; then
      [ "$BUMP" = "none" ] && BUMP="patch"
    fi
  done <<< "$COMMITS"
fi

NEXT_VER="$CURRENT_VER"
case "$BUMP" in
  major) NEXT_VER="$((MAJOR + 1)).0.0" ;;
  minor) NEXT_VER="${MAJOR}.$((MINOR + 1)).0" ;;
  patch) NEXT_VER="${MAJOR}.${MINOR}.$((PATCH + 1))" ;;
  none)  NEXT_VER="$CURRENT_VER" ;;
esac

if $OUTPUT_ENV; then
  echo "CURRENT_VERSION=$CURRENT_VER"
  echo "BUMP=$BUMP"
  echo "NEXT_VERSION=$NEXT_VER"
  echo "SHOULD_RELEASE=$([ "$BUMP" != "none" ] && echo true || echo false)"
else
  echo "Current: v$CURRENT_VER | Bump: $BUMP | Next: v$NEXT_VER"
  if [ "$BUMP" = "none" ]; then
    echo "No release needed: no features, fixes or breaking changes since the last one."
  fi
fi
