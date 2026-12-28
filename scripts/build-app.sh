#!/bin/sh
# Bundle a release build of the executable into
# build/Digital Clock.app.
set -eu

cd "$(dirname "$0")/.."

APP_NAME="Digital Clock"
APP_DIR="build/$APP_NAME.app"
BIN_DIR="$APP_DIR/Contents/MacOS"
RES_DIR="$APP_DIR/Contents/Resources"

swift build -c release "$@"

rm -rf "$APP_DIR"
mkdir -p "$BIN_DIR" "$RES_DIR"

cp ".build/release/DigitalClock" "$BIN_DIR/DigitalClock"

cp -R Sources/DigitalClock/Resources/*.lproj "$RES_DIR/"

# App icon: render Assets/AppIcon.svg at every .icns size. The standard
# About panel shows this icon via CFBundleIconFile below.
if command -v rsvg-convert >/dev/null 2>&1 \
    && command -v iconutil >/dev/null 2>&1; then
    ICONSET_DIR="$(mktemp -d)/AppIcon.iconset"
    mkdir -p "$ICONSET_DIR"
    for spec in \
        "16 icon_16x16" "32 icon_16x16@2x" \
        "32 icon_32x32" "64 icon_32x32@2x" \
        "128 icon_128x128" "256 icon_128x128@2x" \
        "256 icon_256x256" "512 icon_256x256@2x" \
        "512 icon_512x512" "1024 icon_512x512@2x"; do
        set -- $spec
        rsvg-convert -w "$1" -h "$1" Assets/AppIcon.svg \
            -o "$ICONSET_DIR/$2.png"
    done
    if ! iconutil -c icns "$ICONSET_DIR" -o "$RES_DIR/AppIcon.icns"; then
        # Pack the PNG representations directly if iconutil fails.
        python3 - "$ICONSET_DIR" "$RES_DIR/AppIcon.icns" <<'PYTHON'
import struct
import sys
from pathlib import Path


def chunk(tag, data):
    return struct.pack(">4sI", tag, len(data) + 8) + data


sizes = [16, 32, 128, 256, 512]
tags = [b"icp4", b"icp5", b"ic07", b"ic08", b"ic09"]
retina = [b"ic11", b"ic12", b"ic13", b"ic14", b"ic10"]
images = bytearray()
for size, tag, double in zip(sizes, tags, retina):
    for suffix, code in [("", tag), ("@2x", double)]:
        name = f"icon_{size}x{size}{suffix}.png"
        images.extend(chunk(code, (Path(sys.argv[1]) / name).read_bytes()))
Path(sys.argv[2]).write_bytes(chunk(b"icns", images))
PYTHON
    fi
    rm -rf "$(dirname "$ICONSET_DIR")"
else
    echo "warning: rsvg-convert/iconutil not found; no app icon" >&2
fi

cat > "$APP_DIR/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
    "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleExecutable</key>
    <string>DigitalClock</string>
    <key>CFBundleIdentifier</key>
    <string>com.github.fujiishigeki.DigitalClock</string>
    <key>CFBundleName</key>
    <string>Digital Clock</string>
    <key>CFBundleDisplayName</key>
    <string>Digital Clock</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
</dict>
</plist>
PLIST

echo "Created $APP_DIR"
