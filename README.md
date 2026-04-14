# eazyBI Screensaver

A macOS screensaver featuring floating bar charts, trend lines with markers, 
data labels, and the eazyBI logo — all rendered with the eazyBI color palette.

## Project structure

```
build.sh                         Build script (no Xcode.app required)
eazyBI-Screensaver/
  eazyBIScreensaverView.swift    ScreenSaverView subclass (hosts WKWebView)
  WKWebViewPrivate.h/.m          ObjC helper to disable WebKit occlusion detection
  Info.plist                     Bundle metadata + principal class
  Resources/
    eazybi-screensaver.html      Self-contained animation (canvas + JS)
eazybi-screensaver.html          Standalone copy (open in browser to preview)
```

## Building

Requires Xcode Command Line Tools (`xcode-select --install`). Does **not** require Xcode.app.

```bash
./build.sh
```

This compiles a universal binary (x86_64 + arm64), assembles the `.saver` bundle, and ad-hoc signs it. Output: `build/eazyBI Screensaver.saver`.

## Installing

```bash
cp -R "build/eazyBI Screensaver.saver" ~/Library/Screen\ Savers/
```

Then: **System Settings → Screen Saver** → select "eazyBI Screensaver".

> **Tip:** If updating an existing install, kill cached processes first:
> ```bash
> killall System\ Settings 2>/dev/null; killall legacyScreenSaver 2>/dev/null
> ```

## Distributing to colleagues

### Simple: share the .saver file

Zip the `.saver` bundle and share it. Recipients double-click to install.

**Gatekeeper note:** Since the bundle is ad-hoc signed, recipients will see
an "unidentified developer" warning. They can either:
- Right-click → Open (bypasses for that file), or
- System Settings → Privacy & Security → "Open Anyway"

### Better: sign and notarize

With an Apple Developer account ($99/year), sign and notarize for
warning-free installs:

```bash
codesign --force --deep --sign "Developer ID Application: Your Name (TEAMID)" \
  "eazyBI Screensaver.saver"

ditto -c -k --keepParent "eazyBI Screensaver.saver" screensaver.zip

xcrun notarytool submit screensaver.zip \
  --apple-id "you@example.com" \
  --team-id "TEAMID" \
  --password "app-specific-password" \
  --wait

xcrun stapler staple "eazyBI Screensaver.saver"
```

## Technical notes

- **WKWebView occlusion fix:** The screensaver host (`legacyScreenSaver.appex`)
  causes WKWebView to think it's not visible, which pauses `requestAnimationFrame`
  and throttles JS timers. The ObjC helper calls the private API
  `_setWindowOcclusionDetectionEnabled:NO` to prevent this.

- **CLT modulemap workaround:** The build script uses a VFS overlay to work around
  a duplicate `SwiftBridging` module definition bug in Apple's Command Line Tools.

- **Delta-time animation:** The JS animation is frame-rate independent — speed is
  consistent whether the WebView runs at 60fps or 120fps.

- **Retina:** The HTML uses `window.devicePixelRatio` for crisp rendering on
  all displays.

## Customization

Edit `eazyBI-Screensaver/Resources/eazybi-screensaver.html` to adjust:
- `eazyPalette` array — colors
- Element counts (bars, clusters, trends, logos) — density
- Speed/drift values — motion character
- Fade alpha in `frame()` — trail length (lower = longer trails)
