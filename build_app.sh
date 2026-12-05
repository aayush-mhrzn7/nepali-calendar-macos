#!/bin/zsh
# Builds NepaliCalendar.app (menu-bar only, no Dock icon).
set -e
cd "$(dirname "$0")"
swift build -c release
APP=NepaliCalendar.app
rm -rf $APP && mkdir -p $APP/Contents/MacOS
cp "$(swift build -c release --show-bin-path)/NepaliCalendar" $APP/Contents/MacOS/
cat > $APP/Contents/Info.plist <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleName</key><string>NepaliCalendar</string>
<key>CFBundleIdentifier</key><string>com.local.nepalicalendar</string>
<key>CFBundleExecutable</key><string>NepaliCalendar</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleVersion</key><string>1</string>
<key>LSUIElement</key><true/>
</dict></plist>
P
codesign --force --sign - $APP
echo "Built $APP. Run: open $APP"
