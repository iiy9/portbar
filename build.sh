#!/bin/zsh
# Builds Portbar.app into build/.
#   ./build.sh           build only
#   ./build.sh install   build, copy to /Applications and open
# Signs for this Mac only by default. Set SIGN_ID to use a certificate:
#   SIGN_ID="Developer ID Application: ..." ./build.sh
set -e
cd "${0:h}"
VERSION=0.1.0
APP=build/Portbar.app
TARGET=arm64-apple-macosx26.0

rm -rf $APP
mkdir -p $APP/Contents/MacOS $APP/Contents/Resources
swiftc -O -swift-version 5 -target $TARGET -module-cache-path build/ModuleCache \
  Sources/*.swift -o $APP/Contents/MacOS/Portbar
# macOS 27 changes menu bar clicks for apps linked with its SDK. Record the SDK
# Portbar was tested with, so every build behaves the same.
vtool -set-build-version macos 26.0 26.5 -replace -output $APP/Contents/MacOS/Portbar $APP/Contents/MacOS/Portbar 2>/dev/null
cp AppIcon.icns $APP/Contents/Resources/
cat > $APP/Contents/Info.plist <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>io.github.iiy9.portbar</string>
<key>CFBundleName</key><string>Portbar</string>
<key>CFBundleExecutable</key><string>Portbar</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>$VERSION</string>
<key>CFBundleVersion</key><string>$VERSION</string>
<key>LSMinimumSystemVersion</key><string>26.0</string>
<key>LSUIElement</key><true/>
</dict></plist>
P
if [[ -n "$SIGN_ID" ]]; then
  codesign --force --options runtime --timestamp -s "$SIGN_ID" $APP
else
  codesign --force -s - $APP
fi
echo "Built $PWD/$APP"
if [[ "$1" == install ]]; then PORTBAR_APP=$PWD/$APP ./portbar install; fi
