#import "WKWebViewPrivate.h"

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wincomplete-implementation"

@implementation WKWebView (OcclusionFix)
// _setWindowOcclusionDetectionEnabled: is already implemented by WebKit;
// we only declare it in the header so the compiler sees it.
@end

#pragma clang diagnostic pop

void WKWebView_disableOcclusionDetection(WKWebView *webView) {
    if ([webView respondsToSelector:@selector(_setWindowOcclusionDetectionEnabled:)]) {
        [webView _setWindowOcclusionDetectionEnabled:NO];
    }
}
