# eazyBI Screensaver

A macOS screensaver featuring floating bar charts, trend lines with markers, 
data labels, and the eazyBI logo — all rendered with the eazyBI color palette.

## Project structure

```
eazyBI-Screensaver.xcodeproj/    Xcode project
eazyBI-Screensaver/
  eazyBIScreensaverView.swift    ScreenSaverView subclass (hosts WKWebView)
  Info.plist                     Bundle metadata + principal class
  Resources/
    eazybi-screensaver.html      Self-contained animation (canvas + JS)
```

## Building

### Option A: Xcode (GUI)

1. Open `eazyBI-Screensaver.xcodeproj` in Xcode
2. Select the "eazyBI Screensaver" scheme
3. Product → Build (⌘B)
4. The `.saver` bundle appears in DerivedData:
   `~/Library/Developer/Xcode/DerivedData/eazyBI-Screensaver-*/Build/Products/Release/eazyBI Screensaver.saver`

### Option B: Command line

```bash
xcodebuild -project eazyBI-Screensaver.xcodeproj \
           -target "eazyBI Screensaver" \
           -configuration Release \
           build

# Find the output
find ~/Library/Developer/Xcode/DerivedData -name "*.saver" -path "*/Release/*"
```

## Installing locally

Double-click the `.saver` file — macOS will prompt to install it for the 
current user or all users. Then go to System Settings → Screen Saver and 
select "eazyBI Screensaver".

Alternatively, copy manually:

```bash
# Current user only
cp -R "eazyBI Screensaver.saver" ~/Library/Screen\ Savers/

# All users (requires admin)
sudo cp -R "eazyBI Screensaver.saver" /Library/Screen\ Savers/
```

## Distributing to colleagues

### Simple: share the .saver file

After building, zip the `.saver` bundle and share it. Recipients double-click 
to install. 

**Gatekeeper note:** Since the bundle isn't signed with a Developer ID, 
recipients will see "unidentified developer" warning. They can either:
- Right-click → Open (bypasses for that file), or
- System Settings → Privacy & Security → "Open Anyway"

### Better: sign and notarize

If you have an Apple Developer account ($99/year), you can sign and notarize 
so it installs without warnings:

```bash
# Sign with Developer ID
codesign --force --deep --sign "Developer ID Application: Your Name (TEAMID)" \
  "eazyBI Screensaver.saver"

# Create a zip for notarization
ditto -c -k --keepParent "eazyBI Screensaver.saver" screensaver.zip

# Submit for notarization
xcrun notarytool submit screensaver.zip \
  --apple-id "you@example.com" \
  --team-id "TEAMID" \
  --password "app-specific-password" \
  --wait

# Staple the ticket
xcrun stapler staple "eazyBI Screensaver.saver"
```

### Wrap in a .pkg installer (optional)

For a more polished distribution:

```bash
pkgbuild --component "eazyBI Screensaver.saver" \
         --install-location "/Library/Screen Savers" \
         --identifier "com.eazybi.screensaver" \
         --version "1.0" \
         "eazyBI-Screensaver-1.0.pkg"
```

This creates a standard macOS installer package. Sign/notarize the .pkg too 
if distributing outside your team.

## macOS compatibility notes

- **macOS 14+**: Screen savers using WKWebView in `.saver` bundles may hit 
  sandbox restrictions. If the preview works but the actual screensaver shows 
  black, you may need to move the `.saver` to `/Library/Screen Savers/` 
  (system-wide) instead of `~/Library/Screen Savers/` (per-user).

- **macOS 15+**: Apple further tightened screensaver sandboxing. If WKWebView 
  fails entirely, the fallback approach is to port the canvas logic to native 
  Core Animation / SpriteKit (no web view needed). The animation logic is 
  straightforward to port — it's just rectangles, bezier curves, and circles.

- **Retina**: The HTML uses `window.devicePixelRatio` for crisp rendering on 
  all displays.

## Customization

Edit `Resources/eazybi-screensaver.html` to adjust:
- `eazyPalette` array — colors
- Element counts (bars, clusters, trends, logos) — density
- Speed/drift values — motion character
- `rgba(11, 18, 40, 0.1)` alpha in `frame()` — trail length (lower = longer trails)
