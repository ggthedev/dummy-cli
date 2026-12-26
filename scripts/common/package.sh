#!/usr/bin/env bash
# Packs a macOS app or command-line tool for people outside the App Store: a disk image
# (.dmg) for an app, an installer (.pkg) for a command-line tool. It signs the package, has
# Apple check it, and tests the result. Only on a Mac, and only when you ask.
#   make package                 a command-line tool, or the app given in APP
#   make package APP=path/My.app
# Settings: KIND=dmg or pkg     choose the other form
#           UNSIGNED=1          no signing, only to try it on your own Mac
#           NOTARY_PROFILE=...  the name your login is saved under (default: notary)
#           SIGN_APP, SIGN_PKG  which certificate, if you have several
set -euo pipefail
say() { printf '\n==> %s\n' "$*"; }
die() { echo "Stopped: $*" >&2; exit 1; }

name="${1:?name}" id="${2:?identifier}" item="${APP:-${3:-}}"
[ "$(uname -s)" = Darwin ] || die "this only works on a Mac"
[ -e "$item" ] || die "nothing to pack at \"${item:-(nothing given)}\". Build it first, or give the app: make package APP=path/My.app"
item="${item%/}"
case "$item" in *.app) what=app; kind="${KIND:-dmg}" ;; *) what=tool; kind="${KIND:-pkg}" ;; esac
case "$kind" in dmg|pkg) ;; *) die "KIND must be dmg or pkg" ;; esac

# The version is the released one, or marked as "dev" if this isn't exactly a release.
version="$(sed -n 's/^## \[\([0-9][^]]*\)\].*/\1/p' CHANGELOG.md | head -n 1)"; version="${version:-0.0.0}"
label="$version"
if [ "$(git describe --tags --exact-match HEAD 2>/dev/null)" != "v$version" ] || [ -n "$(git status --porcelain)" ]; then
  label="$version-dev"; echo "Note: this isn't exactly the released version, so the file is marked \"dev\"."
fi

# Finds the one certificate of this kind in the keychain.
certificate() {
  local found; found="$(security find-identity -v | sed -n "s/.*\"\($1: .*\)\"/\1/p" | sort -u)"
  [ -n "$found" ] || die "no \"$1\" certificate on this Mac. The one for iOS or the App Store is a different one. Make it in Xcode: Settings, Accounts, Manage Certificates. To only try the package here, use UNSIGNED=1."
  [ "$(printf '%s\n' "$found" | wc -l)" -eq 1 ] || die "several certificates found. Choose one with $2=\"...\":
$found"
  printf '%s\n' "$found"
}
if [ -z "${UNSIGNED:-}" ]; then
  app_cert="${SIGN_APP:-$(certificate "Developer ID Application" SIGN_APP)}"
  [ "$kind" = dmg ] || pkg_cert="${SIGN_PKG:-$(certificate "Developer ID Installer" SIGN_PKG)}"
  profile="${NOTARY_PROFILE:-notary}"
  xcrun notarytool history --keychain-profile "$profile" >/dev/null 2>&1 ||
    die "Apple's checking service doesn't accept the saved login \"$profile\". Save it once, by yourself, with: xcrun notarytool store-credentials $profile"
else label="$label-unsigned"; fi

tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
mkdir -p dist "$tmp/files"
copy="$tmp/files/$(basename "$item")"; ditto "$item" "$copy"
if [ "$what" = tool ]; then program="$copy"
else program="$copy/Contents/MacOS/$(defaults read "$copy/Contents/Info" CFBundleExecutable)"; fi
echo "Runs on: $(lipo -archs "$program")"

# Signs from the inside out, because a signature covers everything within it.
sign() { codesign --force --options runtime --timestamp --sign "$app_cert" "$@"; }
if [ -z "${UNSIGNED:-}" ]; then
  say "Signing"
  if [ "$what" = tool ]; then sign --identifier "$id" "$copy"
  elif grep -qF "Authority=$app_cert" <<<"$(codesign -dvv "$copy" 2>&1)"; then echo "Already signed by Xcode with this certificate."
  else
    find "$copy/Contents" -depth ! -type l \( -name '*.framework' -o -name '*.dylib' -o -name '*.so' -o -name '*.xpc' -o -name '*.appex' -o -name '*.app' \) -print0 |
      while IFS= read -r -d '' part; do sign --preserve-metadata=identifier,entitlements "$part"; done
    sign --preserve-metadata=identifier,entitlements "$copy"
  fi
  codesign --verify --strict --deep "$copy"
fi

out="dist/$name-$label.$kind"; rm -f "$out"
say "Building $out"
if [ "$kind" = dmg ]; then
  [ "$what" = tool ] || ln -s /Applications "$tmp/files/Applications"
  for file in LICENSE NOTICE README.md; do if [ "$what" = tool ] && [ -f "$file" ]; then cp "$file" "$tmp/files/"; fi; done
  hdiutil create -quiet -volname "$name $version" -srcfolder "$tmp/files" -format UDZO -o "$out"
  [ -n "${UNSIGNED:-}" ] || codesign --sign "$app_cert" --timestamp --identifier "$id.dmg" "$out"
else
  if [ "$what" = app ]; then content=(--component "$copy" /Applications)
  else
    pkgbuild --quiet --root "$tmp/files" --install-location /usr/local/bin --identifier "$id.pkg" --version "$version" "$tmp/part.pkg"
    content=(--package "$tmp/part.pkg")
  fi
  if [ -n "${UNSIGNED:-}" ]; then productbuild --quiet "${content[@]}" "$out"
  else productbuild --quiet --sign "$pkg_cert" --timestamp "${content[@]}" "$out"; fi
fi

if [ -z "${UNSIGNED:-}" ]; then
  say "Sending it to Apple to be checked (usually a few minutes)"
  xcrun notarytool submit "$out" --keychain-profile "$profile" --wait 2>&1 | tee "$tmp/answer"
  ticket="$(sed -n 's/^ *id: *//p' "$tmp/answer" | head -n 1)"
  if ! grep -q 'status: Accepted' "$tmp/answer"; then
    [ -z "$ticket" ] || xcrun notarytool log "$ticket" --keychain-profile "$profile" || true
    mv "$out" "dist/REJECTED-$(basename "$out")"; die "Apple didn't accept it. The reasons are listed here."
  fi
  xcrun stapler staple "$out"
  say "Checking it the way another Mac will"
  if [ "$kind" = dmg ]; then spctl --assess --type open --context context:primary-signature --verbose "$out"
  else spctl --assess --type install --verbose "$out"; fi
fi
(cd dist && shasum -a 256 "$(basename "$out")" > "$(basename "$out").sha256")
say "Ready: $out"
[ -z "${UNSIGNED:-}" ] || echo "Not signed: macOS will block it on other Macs. Don't give it to anyone."
