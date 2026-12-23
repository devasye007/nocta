#!/bin/bash
# bash Scripts/make-app.sh           builds NOCTA for macOS 12 and newer and packs it as dist/NOCTA-macOS12.zip
# bash Scripts/make-app.sh install   builds NOCTA for this Mac, puts it in Applications and opens it
set -e
cd "$(dirname "$0")/.."

echo "Building (this takes a few minutes the first time)..."
ARCHS="--arch arm64 --arch x86_64"
[ "$1" = "install" ] && ARCHS=""          # only this Mac's own chip: much quicker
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
    <key>NSAudioCaptureUsageDescription</key>
    <string>NOCTA listens to your music player so the waves and lights move on the real beat. Nothing is recorded.</string>
</dict>
</plist>
PLIST

# A free "ad-hoc" signature. By default that ties macOS's permissions to this exact build, so every update would lose them;
# naming the app instead lets the permissions carry over.
codesign --force --deep --sign - --requirements '=designated => identifier "com.devasye.nocta"' "$APP"

if [ "$1" = "install" ]; then
    osascript -e 'quit app id "com.devasye.nocta"' > /dev/null 2>&1 || true
    pkill -x NOCTA > /dev/null 2>&1 || true
    sleep 1
    # Bring over the settings made while running from Terminal, the first time only.
    if ! defaults read com.devasye.nocta > /dev/null 2>&1 && defaults read NOCTA > /dev/null 2>&1; then
        defaults export NOCTA - | defaults import com.devasye.nocta - || true
    fi
    # Permissions given to a build signed the old way no longer match: clear NOCTA's own, once, so macOS asks again.
    if [ -d /Applications/NOCTA.app ] && codesign -d -r- /Applications/NOCTA.app 2>&1 | grep -q "cdhash"; then
        tccutil reset AppleEvents com.devasye.nocta > /dev/null 2>&1 || true
        tccutil reset AudioCapture com.devasye.nocta > /dev/null 2>&1 || true
    fi
    rm -rf /Applications/NOCTA.app
    ditto "$APP" /Applications/NOCTA.app
    open /Applications/NOCTA.app
    echo
    echo "Done. NOCTA is in your Applications folder and is opening now."
    exit 0
fi

( cd dist && ditto -c -k --keepParent NOCTA.app NOCTA-macOS12.zip )

echo
echo "Done: $(pwd)/dist/NOCTA-macOS12.zip"
echo "Chips inside: $(lipo -archs "$APP/Contents/MacOS/NOCTA")"
echo "Lowest macOS:"; otool -l "$APP/Contents/MacOS/NOCTA" | grep -A4 LC_BUILD_VERSION | grep -E "minos|sdk" || true
open dist
