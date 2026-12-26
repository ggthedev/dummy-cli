#!/bin/sh
# Checks that each tool is installed and new enough. Installs nothing.
# Usage: doctor.sh tool:minimum ...   ("any" accepts every version)
bad=0
for item in "$@"; do
  tool=${item%:*}; min=${item##*:}
  if ! command -v "$tool" >/dev/null 2>&1; then
    printf '  MISSING  %s\n' "$tool"; bad=1; continue
  fi
  if [ "$min" = any ]; then printf '  ok       %s\n' "$tool"; continue; fi
  have=
  for flag in --version version -version; do
    have=$("$tool" $flag 2>/dev/null | grep -oE '[0-9]+(\.[0-9]+)+' | head -n 1)
    [ -n "$have" ] && break
  done
  if [ -z "$have" ]; then
    printf '  UNKNOWN  %s (could not read its version, need %s)\n' "$tool" "$min"; bad=1
  elif awk -v a="$have" -v b="$min" 'BEGIN {
      n = split(a, x, "."); m = split(b, y, "."); if (m > n) n = m
      for (i = 1; i <= n; i++) { if (x[i]+0 > y[i]+0) exit 0; if (x[i]+0 < y[i]+0) exit 1 } }'; then
    printf '  ok       %s %s\n' "$tool" "$have"
  else
    printf '  TOO OLD  %s %s (need %s)\n' "$tool" "$have" "$min"; bad=1
  fi
done
if git rev-parse --git-dir >/dev/null 2>&1 && [ "$(git config core.hooksPath)" != scripts/common/hooks ]; then
  echo "  OFF      commit checks (run make hooks)"; bad=1
fi
if git rev-parse --git-dir >/dev/null 2>&1; then
  if [ -n "$(git config user.email)" ]; then echo "  author   $(git config user.name) <$(git config user.email)>"
  else echo "  MISSING  commit author (set git config user.name and user.email)"; bad=1; fi
fi
case ":$PATH:" in
  *"/scripts/common/ai:"*) echo "  ok       handoff reminder" ;;
  *) echo "  note     no handoff reminder when an AI tool closes (optional: install direnv, then run direnv allow)" ;;
esac
[ $bad = 0 ] && echo "All good." || echo "Fix the items above, then run make doctor again."
exit $bad
