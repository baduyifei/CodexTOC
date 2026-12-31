#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
version=$(cat VERSION)
test -z "$(git status --porcelain)" || { echo 'Build from a clean tree.' >&2; exit 1; }
Scripts/test.sh
Scripts/build.sh
name="CodexTOC-v$version-macOS"
app="dist/CodexTOC.app"
test "$(plutil -extract CFBundleShortVersionString raw "$app/Contents/Info.plist")" = "$version"
test "$(plutil -extract CFBundleVersion raw "$app/Contents/Info.plist")" = "$version"
lipo -verify_arch x86_64 arm64 "$app/Contents/MacOS/CodexTOC"
ditto -c -k --keepParent --norsrc "$app" "dist/$name.zip"
unzip -tq "dist/$name.zip"
(
  cd dist
  shasum -a 256 "$name.zip" > "$name.zip.sha256"
  shasum -a 256 -c "$name.zip.sha256"
)
echo "Source commit $(git rev-parse HEAD)"
