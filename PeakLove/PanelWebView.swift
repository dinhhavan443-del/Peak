import SwiftUI
import WebKit
import UIKit

/// Bọc giao diện HTML (index.html + assets) trong WKWebView.
/// Không đọc/ghi bộ nhớ tiến trình khác — chỉ hiển thị UI và gọi API JSON của server bạn chạy.
struct PanelWebView: UIViewRepresentable {

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let conf = WKWebViewConfiguration()
        conf.allowsInlineMediaPlayback = true
        conf.mediaTypesRequiringUserActionForPlayback = []
        conf.defaultWebpagePreferences.allowsContentJavaScript = true

        // Haptic cho iOS: navigator.vibrate không tồn tại trên iPhone → chuyển sang native
        let hapticJS = """
        (function(){
          var send = function(){
            try { window.webkit.messageHandlers.peak.postMessage({type:'haptic'}); } catch(e){}
            return true;
          };
          try { Object.defineProperty(navigator, 'vibrate', { value: send, configurable: true }); } catch(e){}
        })();
        """
        conf.userContentController.addUserScript(
            WKUserScript(source: hapticJS, injectionTime: .atDocumentStart, forMainFrameOnly: true)
        )
        conf.userContentController.add(context.coordinator, name: "peak")

        let webView = WKWebView(frame: .zero, configuration: conf)
        webView.isOpaque = false
        webView.backgroundColor = UIColor(red: 0.03, green: 0.016, blue: 0.05, alpha: 1)
        webView.scrollView.backgroundColor = UIColor(red: 0.03, green: 0.016, blue: 0.05, alpha: 1)
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.scrollView.bounces = true
        webView.allowsBackForwardNavigationGestures = true
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        if #available(iOS 16.4, *) { webView.isInspectable = true } // Web Inspector khi debug

        let bundle = Bundle.main
        if let url = bundle.url(forResource: "index", withExtension: "html", subdirectory: "www") {
            webView.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        } else if let url = bundle.url(forResource: "index", withExtension: "html") {
            webView.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        } else {
            webView.loadHTMLString("<h1 style='color:#fff'>Thiếu www/index.html</h1>", baseURL: nil)
        }
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    static func dismantleUIView(_ uiView: WKWebView, coordinator: Coordinator) {
        uiView.configuration.userContentController.removeScriptMessageHandler(forName: "peak")
    }

    final class Coordinator: NSObject, WKScriptMessageHandler, WKNavigationDelegate, WKUIDelegate {
        func userContentController(_ userContentController: WKUserContentController,
                                  didReceive message: WKScriptMessage) {
            guard let body = message.body as? [String: Any],
                  let type = body["type"] as? String else { return }
            if type == "haptic" {
                let gen = UIImpactFeedbackGenerator(style: .light)
                gen.prepare()
                gen.impactOccurred()
            }
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            print("[PeakLove] navigation error:", error.localizedDescription)
        }

        // Mở link ngoài (http/https khác server) bằng Safari
        func webView(_ webView: WKWebView,
                     decidePolicyFor navigationAction: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard let url = navigationAction.request.url else { return decisionHandler(.allow) }
            if navigationAction.navigationType == .linkActivated,
               let scheme = url.scheme, scheme == "http" || scheme == "https",
               !url.absoluteString.contains("127.0.0.1"), !url.absoluteString.hasPrefix("file:") {
                UIApplication.shared.open(url)
                return decisionHandler(.cancel)
            }
            decisionHandler(.allow)
        }
    }
}