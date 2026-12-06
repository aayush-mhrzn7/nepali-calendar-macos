#!/bin/zsh
# Builds NepaliCalendar.app (menu-bar only, no Dock icon) and NepaliCalendar.dmg.
set -e
cd "$(dirname "$0")"
swift build -c release
APP=NepaliCalendar.app
rm -rf $APP && mkdir -p $APP/Contents/MacOS
cp "$(swift build -c release --show-bin-path)/NepaliCalendar" $APP/Contents/MacOS/
mkdir -p $APP/Contents/Resources && cp Resources/AppIcon.icns $APP/Contents/Resources/
cat > $APP/Contents/Info.plist <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleName</key><string>NepaliCalendar</string>
<key>CFBundleIdentifier</key><string>com.local.nepalicalendar</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>CFBundleExecutable</key><string>NepaliCalendar</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleVersion</key><string>1</string>
<key>LSUIElement</key><true/>
</dict></plist>
P
codesign --force --sign - $APP

# DMG with an Applications shortcut for drag-and-drop install.
rm -rf dmg_staging NepaliCalendar.dmg && mkdir dmg_staging
cp -R $APP dmg_staging/ && ln -s /Applications dmg_staging/Applications
hdiutil create -quiet -volname NepaliCalendar -srcfolder dmg_staging -ov -format UDZO NepaliCalendar.dmg
rm -rf dmg_staging
echo "Built $APP and NepaliCalendar.dmg. Run: open $APP"
