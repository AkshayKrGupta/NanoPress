#!/bin/bash
set -e

# --------------------------------------------
#  Build .app Bundle for NanoPress
# --------------------------------------------

APP_NAME="NanoPress"
BUILD_DIR=".build/apple/Products/Release"
APP_BUNDLE="$APP_NAME.app"
CONTENTS_DIR="$APP_BUNDLE/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"
ICON_SOURCE="Sources/NanoPress/Resources/AppIcon.png"

if [ ! -f "$ICON_SOURCE" ]; then
    ICON_SOURCE="AppIcon.png"
fi

echo "🚀 Starting Release Build for $APP_NAME..."

# 1. Build Universal Release Binary
echo "📦 Compiling Swift Package (Universal arm64 + x86_64)..."
swift build -c release --arch arm64 --arch x86_64

# 2. Setup Bundle Directory
echo "📂 Creating App Bundle structure..."
rm -rf "$APP_BUNDLE"
mkdir -p "$MACOS_DIR"
mkdir -p "$RESOURCES_DIR"

# 3. Copy Executable
echo "📋 Copying binary..."
cp "$BUILD_DIR/$APP_NAME" "$MACOS_DIR/"

# 4. Copy Resource Bundle
RESOURCE_BUNDLE="$BUILD_DIR/NanoPress_NanoPress.bundle"
if [ -d "$RESOURCE_BUNDLE" ]; then
    echo "📦 Copying SPM resource bundle..."
    cp -R "$RESOURCE_BUNDLE" "$RESOURCES_DIR/"
fi

# 5. Generate and copy ICNS icon
echo "🎨 Creating App Icon..."
if [ -f "$ICON_SOURCE" ]; then
    ./scripts/create_icns.sh "$ICON_SOURCE" "$RESOURCES_DIR/AppIcon.icns"
fi

# 6. Generate Info.plist
echo "📝 Writing Info.plist..."
cat > "$CONTENTS_DIR/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>$APP_NAME</string>
    <key>CFBundleIdentifier</key>
    <string>com.antigravity.$APP_NAME</string>
    <key>CFBundleName</key>
    <string>$APP_NAME</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleDocumentTypes</key>
    <array>
        <dict>
            <key>CFBundleTypeName</key>
            <string>Supported Images</string>
            <key>CFBundleTypeRole</key>
            <string>Viewer</string>
            <key>LSHandlerRank</key>
            <string>Alternate</string>
            <key>LSItemContentTypes</key>
            <array>
                <string>public.image</string>
                <string>public.jpeg</string>
                <string>public.png</string>
                <string>public.heic</string>
                <string>public.tiff</string>
            </array>
        </dict>
        <dict>
            <key>CFBundleTypeName</key>
            <string>PDF Documents</string>
            <key>CFBundleTypeRole</key>
            <string>Viewer</string>
            <key>LSHandlerRank</key>
            <string>Alternate</string>
            <key>LSItemContentTypes</key>
            <array>
                <string>com.adobe.pdf</string>
            </array>
        </dict>
        <dict>
            <key>CFBundleTypeName</key>
            <string>Folders</string>
            <key>CFBundleTypeRole</key>
            <string>Viewer</string>
            <key>LSHandlerRank</key>
            <string>Alternate</string>
            <key>LSItemContentTypes</key>
            <array>
                <string>public.folder</string>
            </array>
        </dict>
    </array>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSSupportsAutomaticGraphicsSwitching</key>
    <true/>
</dict>
</plist>
EOF

# 7. Ad-hoc Sign
echo "🔐 Signing app bundle..."
codesign --force --deep --sign - "$APP_BUNDLE"

echo "✅ App bundle created successfully: $APP_BUNDLE"
