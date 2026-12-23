#!/bin/bash
# Builds NOCTA for macOS 12 and newer and packs it as dist/NOCTA-macOS12.zip.
set -e
cd "$(dirname "$0")/.."

echo "Building (this takes a few minutes the first time)..."
ARCHS="--arch arm64 --arch x86_64"
if ! swift build -c release $ARCHS > build.log 2>&1; then
    echo
    echo "BUILD FAILED. Copy everything between the lines below and send it to Claude:"
    echo "-----------------------------------------------------------------------"
    grep -E "\.swift:[0-9]+:[0-9]+: error" build.log | sort -u
    echo "-----------------------------------------------------------------------"
    exit 1
fi
BIN="$(swift build -c release $ARCHS --show-bin-path)/NOCTA"

APP="dist/NOCTA.app"
rm -rf dist
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/NOCTA"

cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key><string>NOCTA</string>
    <key>CFBundleDisplayName</key><string>NOCTA</string>
    <key>CFBundleIdentifier</key><string>com.devasye.nocta</string>
    <key>CFBundleExecutable</key><string>NOCTA</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>1.0</string>
    <key>CFBundleVersion</key><string>1</string>
    <key>LSMinimumSystemVersion</key><string>12.0</string>
    <key>NSHighResolutionCapable</key><true/>
    <key>NSAppleEventsUsageDescription</key>
    <string>NOCTA reads what Spotify or Music is playing so it can show the lyrics.</string>
</dict>
</plist>
PLIST

# A free "ad-hoc" signature, so macOS will run it and remember its permissions.
codesign --force --deep --sign - "$APP"

( cd dist && ditto -c -k --keepParent NOCTA.app NOCTA-macOS12.zip )

echo
echo "Done: $(pwd)/dist/NOCTA-macOS12.zip"
echo "Chips inside: $(lipo -archs "$APP/Contents/MacOS/NOCTA")"
echo "Lowest macOS:"; otool -l "$APP/Contents/MacOS/NOCTA" | grep -A4 LC_BUILD_VERSION | grep -E "minos|sdk" || true
open dist
