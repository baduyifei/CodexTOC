#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
version=$(cat VERSION)
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || exit 1
app=dist/CodexTOC.app
mkdir -p .build/CodexTOC.iconset "$app/Contents"/{MacOS,Resources}
cat Sources/BrandGlyph.swift Scripts/Icon.swift | swift - .build/CodexTOC.iconset
iconutil -c icns .build/CodexTOC.iconset -o "$app/Contents/Resources/CodexTOC.icns"
for arch in x86_64 arm64; do
  swiftc -O -whole-module-optimization -warnings-as-errors -target "$arch-apple-macosx13.0" \
    -module-name CodexTOC Sources/*.swift -o ".build/CodexTOC-$arch"
done
lipo -create .build/CodexTOC-{x86_64,arm64} -output "$app/Contents/MacOS/CodexTOC"
cat > "$app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleName</key><string>CodexTOC</string>
<key>CFBundleIdentifier</key><string>local.codextoc.navigator</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleExecutable</key><string>CodexTOC</string>
<key>CFBundleIconFile</key><string>CodexTOC</string>
<key>CFBundleShortVersionString</key><string>$version</string>
<key>CFBundleVersion</key><string>$version</string>
<key>LSMinimumSystemVersion</key><string>13.0</string>
<key>LSUIElement</key><true/>
<key>NSHighResolutionCapable</key><true/>
<key>NSAccessibilityUsageDescription</key><string>仅用于在 Codex 会话内定位提问及滚动到首尾。</string>
</dict></plist>
PLIST
plutil -lint "$app/Contents/Info.plist"
codesign --force --sign - --timestamp=none "$app"
codesign --verify --strict --verbose=2 "$app"
lipo -archs "$app/Contents/MacOS/CodexTOC"
echo "Built CodexTOC v$version"
