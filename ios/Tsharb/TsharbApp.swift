import SwiftUI
import WebKit

@main
struct TsharbApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

struct ContentView: View {
    @State private var loading = true
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            WebView(loading: $loading).ignoresSafeArea(edges: .bottom)
            if loading {
                VStack(spacing: 16) {
                    Text("T").font(.system(size: 72, weight: .black)).foregroundColor(.orange)
                    Text("Tsharb").font(.title2.bold()).foregroundColor(.white)
                    ProgressView().tint(.orange)
                }
            }
        }
    }
}

struct WebView: UIViewRepresentable {
    @Binding var loading: Bool
    func makeCoordinator() -> Coordinator { Coordinator(self) }
    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        config.allowsInlineMediaPlayback = true
        let web = WKWebView(frame: .zero, configuration: config)
        web.navigationDelegate = context.coordinator
        web.uiDelegate = context.coordinator
        web.allowsBackForwardNavigationGestures = true
        web.customUserAgent = (web.value(forKey: "userAgent") as? String ?? "") + " TsharbIOS/1.0"
        web.load(URLRequest(url: URL(string: "https://tsharb.web.app/?source=ios-app")!))
        return web
    }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        var parent: WebView
        init(_ parent: WebView) { self.parent = parent }
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) { parent.loading = false }
        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) { parent.loading = false }
        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard let url = navigationAction.request.url else { decisionHandler(.allow); return }
            let scheme = url.scheme?.lowercased() ?? ""
            let host = url.host?.lowercased() ?? ""
            let internalHost = host == "tsharb.web.app" || host.hasSuffix(".firebaseapp.com") || host == "accounts.google.com" || host.hasSuffix(".google.com") || host.hasSuffix(".gstatic.com") || host.hasSuffix(".googleapis.com")
            if scheme == "https" && internalHost { decisionHandler(.allow); return }
            if ["https", "http", "mailto", "tel"].contains(scheme) {
                UIApplication.shared.open(url)
                decisionHandler(.cancel); return
            }
            decisionHandler(.allow)
        }
        func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
            if let url = navigationAction.request.url { webView.load(URLRequest(url: url)) }
            return nil
        }
    }
}
