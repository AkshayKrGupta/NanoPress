#!/bin/bash
set -e

# Generate AppIcon.icns from PNG
SOURCE_ICON="${1:-AppIcon.png}"
OUTPUT_ICNS="${2:-AppIcon.icns}"

if [ ! -f "$SOURCE_ICON" ]; then
    if [ -f "Sources/NanoPress/Resources/AppIcon.png" ]; then
        SOURCE_ICON="Sources/NanoPress/Resources/AppIcon.png"
    else
        echo "❌ Error: Source icon not found at $SOURCE_ICON"
        exit 1
    fi
fi

echo "🎨 Creating ICNS from $SOURCE_ICON..."

ICONSET_DIR="AppIcon.iconset"
rm -rf "$ICONSET_DIR"
mkdir -p "$ICONSET_DIR"

sips -z 16 16     "$SOURCE_ICON" --setProperty format png --out "$ICONSET_DIR/icon_16x16.png" > /dev/null
sips -z 32 32     "$SOURCE_ICON" --setProperty format png --out "$ICONSET_DIR/icon_16x16@2x.png" > /dev/null
sips -z 32 32     "$SOURCE_ICON" --setProperty format png --out "$ICONSET_DIR/icon_32x32.png" > /dev/null
sips -z 64 64     "$SOURCE_ICON" --setProperty format png --out "$ICONSET_DIR/icon_32x32@2x.png" > /dev/null
sips -z 128 128   "$SOURCE_ICON" --setProperty format png --out "$ICONSET_DIR/icon_128x128.png" > /dev/null
sips -z 256 256   "$SOURCE_ICON" --setProperty format png --out "$ICONSET_DIR/icon_128x128@2x.png" > /dev/null
sips -z 256 256   "$SOURCE_ICON" --setProperty format png --out "$ICONSET_DIR/icon_256x256.png" > /dev/null
sips -z 512 512   "$SOURCE_ICON" --setProperty format png --out "$ICONSET_DIR/icon_256x256@2x.png" > /dev/null
sips -z 512 512   "$SOURCE_ICON" --setProperty format png --out "$ICONSET_DIR/icon_512x512.png" > /dev/null
sips -z 1024 1024 "$SOURCE_ICON" --setProperty format png --out "$ICONSET_DIR/icon_512x512@2x.png" > /dev/null

iconutil -c icns "$ICONSET_DIR" -o "$OUTPUT_ICNS"
rm -rf "$ICONSET_DIR"

echo "✅ Generated $OUTPUT_ICNS"
