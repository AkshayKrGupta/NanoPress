#!/bin/bash
set -e

# --------------------------------------------
#  DMG Build Script for NanoPress
# --------------------------------------------

APP_PATH="${1:-NanoPress.app}"

if [ ! -d "$APP_PATH" ]; then
    echo "⚠️ App bundle not found at $APP_PATH. Building now..."
    ./scripts/build_app.sh
fi

APP_NAME=$(basename "$APP_PATH" .app)
DMG_NAME="${APP_NAME}.dmg"
STAGING_DIR="${APP_NAME}_dmg_staging"
VOLUME_NAME="$APP_NAME"
ICON_SOURCE="$APP_PATH/Contents/Resources/AppIcon.icns"

echo "🚀 Building DMG for $APP_NAME..."

# 1. Clean Staging
rm -rf "$STAGING_DIR"
rm -f "$DMG_NAME"
mkdir -p "$STAGING_DIR"

# 2. Copy App Bundle & Create Applications Link
echo "📦 Staging application..."
cp -R "$APP_PATH" "$STAGING_DIR/"
ln -s /Applications "$STAGING_DIR/Applications"

# 3. Create DMG
echo "💿 Creating compressed DMG..."
hdiutil create "$DMG_NAME" \
  -volname "$VOLUME_NAME" \
  -srcfolder "$STAGING_DIR" \
  -format UDZO \
  -ov \
  -fs HFS+

# 4. Set Volume Icon if available
if [ -f "$ICON_SOURCE" ]; then
    echo "🎨 Setting volume icon..."
    MOUNT_POINT="/Volumes/$VOLUME_NAME"
    hdiutil detach "$MOUNT_POINT" 2>/dev/null || true
    
    WRITABLE_DMG="${APP_NAME}_writable.dmg"
    hdiutil convert "$DMG_NAME" -format UDRW -o "$WRITABLE_DMG"
    hdiutil attach "$WRITABLE_DMG" -mountpoint "$MOUNT_POINT"
    
    cp "$ICON_SOURCE" "$MOUNT_POINT/.VolumeIcon.icns"
    SetFile -c icnC "$MOUNT_POINT/.VolumeIcon.icns" 2>/dev/null || true
    SetFile -a C "$MOUNT_POINT" 2>/dev/null || true
    
    hdiutil detach "$MOUNT_POINT"
    rm -f "$DMG_NAME"
    hdiutil convert "$WRITABLE_DMG" -format UDZO -o "$DMG_NAME"
    rm -f "$WRITABLE_DMG"
fi

rm -rf "$STAGING_DIR"
echo "✅ Distributable DMG created: $DMG_NAME"
