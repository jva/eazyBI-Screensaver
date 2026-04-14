#import <WebKit/WebKit.h>

@interface WKWebView (OcclusionFix)
- (void)_setWindowOcclusionDetectionEnabled:(BOOL)enabled;
@end

/// Safe wrapper — call from Swift via @_silgen_name.
void WKWebView_disableOcclusionDetection(WKWebView *webView);
