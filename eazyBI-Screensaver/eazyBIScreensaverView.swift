import ScreenSaver
import WebKit

// Defined in WKWebViewPrivate.m — disables WebKit occlusion detection
// so that requestAnimationFrame and JS timers keep running inside the
// screensaver host process (legacyScreenSaver.appex).
@_silgen_name("WKWebView_disableOcclusionDetection")
func disableOcclusionDetection(_ webView: WKWebView)

class eazyBIScreensaverView: ScreenSaverView {

    private var webView: WKWebView?
    private static let processPool = WKProcessPool()

    // MARK: - Lifecycle

    override init?(frame: NSRect, isPreview: Bool) {
        super.init(frame: frame, isPreview: isPreview)
        wantsLayer = true
        layer?.backgroundColor = NSColor.black.cgColor
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func startAnimation() {
        super.startAnimation()
        guard webView == nil else { return }

        let config = WKWebViewConfiguration()
        config.processPool = Self.processPool
        config.preferences.setValue(true, forKey: "allowFileAccessFromFileURLs")

        let wv = WKWebView(frame: bounds, configuration: config)
        wv.autoresizingMask = [.width, .height]
        wv.setValue(false, forKey: "drawsBackground")

        disableOcclusionDetection(wv)

        addSubview(wv)
        webView = wv

        if let url = Bundle(for: type(of: self)).url(
            forResource: "eazybi-screensaver", withExtension: "html") {
            wv.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        }
    }

    override func stopAnimation() {
        super.stopAnimation()
        webView?.evaluateJavaScript("window.stopScreensaver && window.stopScreensaver()")
        webView?.stopLoading()
        webView?.load(URLRequest(url: URL(string: "about:blank")!))
        webView?.removeFromSuperview()
        webView = nil
    }

    // MARK: - Drawing

    override func draw(_ rect: NSRect) {
        NSColor.black.setFill()
        rect.fill()
    }

    // MARK: - Input (prevent WKWebView from stealing focus)

    override func hitTest(_ point: NSPoint) -> NSView? { self }
    override var acceptsFirstResponder: Bool { false }

    // MARK: - Config sheet

    override var hasConfigureSheet: Bool { false }
    override var configureSheet: NSWindow? { nil }
}
