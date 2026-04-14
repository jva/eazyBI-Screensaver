#!/bin/bash
set -euo pipefail

# eazyBI Screensaver — build script
# Requires: Xcode Command Line Tools (xcode-select --install)
# Does NOT require Xcode.app

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SRC_DIR="$SCRIPT_DIR/eazyBI-Screensaver"
BUILD_DIR="$SCRIPT_DIR/build"
BUNDLE_NAME="eazyBI Screensaver"
BUNDLE_DIR="$BUILD_DIR/$BUNDLE_NAME.saver"
SDK="$(xcrun --show-sdk-path)"

echo "==> Cleaning previous build..."
rm -rf "$BUILD_DIR"
mkdir -p "$BUNDLE_DIR/Contents/MacOS"
mkdir -p "$BUNDLE_DIR/Contents/Resources"

# Workaround: Apple Command Line Tools ship two modulemap files that both
# define 'SwiftBridging' (module.modulemap + bridging.modulemap), causing a
# hard "redefinition of module" error.  A VFS overlay maps the duplicate to
# an empty file so only one definition is seen by the compiler.
CLT_SWIFT_DIR="/Library/Developer/CommandLineTools/usr/include/swift"
VFS_OVERLAY=""
VFS_CC=""
if [ -f "$CLT_SWIFT_DIR/module.modulemap" ] && [ -f "$CLT_SWIFT_DIR/bridging.modulemap" ]; then
  echo "==> Applying workaround for duplicate SwiftBridging modulemap..."
  echo "" > "$BUILD_DIR/empty.modulemap"
  cat > "$BUILD_DIR/vfs_overlay.yaml" <<VFSEOF
{
  "version": 0,
  "case-sensitive": "false",
  "roots": [{
    "type": "directory",
    "name": "$CLT_SWIFT_DIR",
    "contents": [{
      "type": "file",
      "name": "module.modulemap",
      "external-contents": "$BUILD_DIR/empty.modulemap"
    }]
  }]
}
VFSEOF
  VFS_OVERLAY="-Xcc -ivfsoverlay -Xcc $BUILD_DIR/vfs_overlay.yaml -vfsoverlay $BUILD_DIR/vfs_overlay.yaml"
  VFS_CC="-ivfsoverlay $BUILD_DIR/vfs_overlay.yaml"
fi

# --- Compile Objective-C helper (occlusion-detection fix) ---

echo "==> Compiling ObjC helper..."
xcrun clang -c \
  -target x86_64-apple-macosx12.0 -isysroot "$SDK" \
  -fobjc-arc -fmodules \
  $VFS_CC \
  -I "$SRC_DIR" \
  -o "$BUILD_DIR/WKWebViewPrivate_x86.o" \
  "$SRC_DIR/WKWebViewPrivate.m"

xcrun clang -c \
  -target arm64-apple-macosx12.0 -isysroot "$SDK" \
  -fobjc-arc -fmodules \
  $VFS_CC \
  -I "$SRC_DIR" \
  -o "$BUILD_DIR/WKWebViewPrivate_arm.o" \
  "$SRC_DIR/WKWebViewPrivate.m"

# --- Compile Swift ---

echo "==> Compiling Swift..."
swiftc \
  -target x86_64-apple-macosx12.0 \
  -sdk "$SDK" \
  -framework ScreenSaver \
  -framework WebKit \
  -framework AppKit \
  -emit-library \
  -module-name eazyBI_Screensaver \
  -import-objc-header "$SRC_DIR/WKWebViewPrivate.h" \
  $VFS_OVERLAY \
  -o "$BUILD_DIR/eazyBI_Screensaver_x86.dylib" \
  "$SRC_DIR/eazyBIScreensaverView.swift" \
  "$BUILD_DIR/WKWebViewPrivate_x86.o"

swiftc \
  -target arm64-apple-macosx12.0 \
  -sdk "$SDK" \
  -framework ScreenSaver \
  -framework WebKit \
  -framework AppKit \
  -emit-library \
  -module-name eazyBI_Screensaver \
  -import-objc-header "$SRC_DIR/WKWebViewPrivate.h" \
  $VFS_OVERLAY \
  -o "$BUILD_DIR/eazyBI_Screensaver_arm.dylib" \
  "$SRC_DIR/eazyBIScreensaverView.swift" \
  "$BUILD_DIR/WKWebViewPrivate_arm.o"

echo "==> Creating universal binary..."
lipo -create \
  "$BUILD_DIR/eazyBI_Screensaver_x86.dylib" \
  "$BUILD_DIR/eazyBI_Screensaver_arm.dylib" \
  -output "$BUNDLE_DIR/Contents/MacOS/eazyBI Screensaver"

echo "==> Copying resources..."
cp "$SRC_DIR/Info.plist" "$BUNDLE_DIR/Contents/"
cp "$SRC_DIR/Resources/eazybi-screensaver.html" "$BUNDLE_DIR/Contents/Resources/"

echo "==> Signing bundle (ad-hoc)..."
codesign --force --deep --sign - "$BUNDLE_DIR"

echo "==> Cleaning intermediate files..."
rm -f "$BUILD_DIR"/*.dylib "$BUILD_DIR"/*.o

echo ""
echo "✓ Built successfully!"
echo "  $BUNDLE_DIR"
echo ""
echo "To install (current user):"
echo "  cp -R \"$BUNDLE_DIR\" ~/Library/Screen\\ Savers/"
echo ""
echo "To install (all users):"
echo "  sudo cp -R \"$BUNDLE_DIR\" /Library/Screen\\ Savers/"
echo ""
echo "Then: System Settings → Screen Saver → select 'eazyBI Screensaver'"
