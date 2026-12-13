#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
DEST="${PRESET_METER_BUILD:-/Volumes/Alian/PresetLevelMeter-Build}"
if [[ ! -d /Volumes/Alian ]]; then echo 'Alian is unavailable; refusing an internal-drive build.' >&2; exit 1; fi
case "$DEST" in /Volumes/Alian/*) ;; *) echo 'Build destination must be on /Volumes/Alian.' >&2; exit 1;; esac
mkdir -p "$DEST/cache" "$DEST/tmp" "$DEST/Preset Level Meter.app/Contents/MacOS"
export TMPDIR="$DEST/tmp"
APP="$DEST/Preset Level Meter.app"
/usr/bin/swiftc -O -parse-as-library -module-cache-path "$DEST/cache" \
  "$ROOT/MeterDSP.swift" "$ROOT/AudioCapture.swift" "$ROOT/LevelMeterApp.swift" \
  -o "$APP/Contents/MacOS/PresetLevelMeter"
cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>PresetLevelMeter</string>
<key>CFBundleIdentifier</key><string>com.privatezero.presetlevelmeter</string>
<key>CFBundleName</key><string>Preset Level Meter</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>0.1.0</string>
<key>CFBundleVersion</key><string>1</string>
<key>LSMinimumSystemVersion</key><string>14.0</string>
<key>NSMicrophoneUsageDescription</key><string>Measure the microphone connected to your audio interface to compare guitar preset loudness. Audio is never played back or saved.</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
/usr/bin/codesign --force --sign - "$APP"
"$APP/Contents/MacOS/PresetLevelMeter" --self-test
printf '%s\n' "$APP"
