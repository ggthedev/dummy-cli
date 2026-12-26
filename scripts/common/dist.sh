#!/usr/bin/env bash
# Packs what "make build" made into dist/, with checksums. Usage: dist.sh PROJECT PROGRAM
set -euo pipefail
name="$1" program="${2:-}"
version="$(sed -n 's/^## \[\([0-9][^]]*\)\].*/\1/p' CHANGELOG.md | head -n 1)"
mkdir -p dist
if [ -n "$program" ] && [ -f "$program" ]; then
  pack="$name-${version:-dev}-$(uname -s | tr '[:upper:]' '[:lower:]')-$(uname -m)"
  tmp="$(mktemp -d)"; mkdir "$tmp/$pack"
  cp "$program" "$tmp/$pack/"
  for file in LICENSE NOTICE README.md; do [ ! -f "$file" ] || cp "$file" "$tmp/$pack/"; done
  tar -czf "dist/$pack.tar.gz" -C "$tmp" "$pack"; rm -rf "$tmp"
fi
cd dist; rm -f SHA256SUMS
if ls ./* >/dev/null 2>&1; then
  { sha256sum -- * 2>/dev/null || shasum -a 256 -- *; } > ../SHA256SUMS.tmp; mv ../SHA256SUMS.tmp SHA256SUMS; ls -1
else echo "Nothing to pack; the release will carry the source code only."; fi
