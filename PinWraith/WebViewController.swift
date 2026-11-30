import UIKit
import WebKit

/// Loads the live PinWraith PWA in a WKWebView. No third-party scripts are injected,
/// so the PWA Content-Security-Policy `script-src 'self'` stays intact.
final class WebViewController: UIViewController, WKNavigationDelegate, WKScriptMessageHandler, WKUIDelegate {
    static let pwaURL = URL(string: "https://majalen3.github.io/arsenal-pro-bowling/")!
    static let pwaHost = "majalen3.github.io"
    static let pwaPathPrefix = "/arsenal-pro-bowling"

    private var webView: WKWebView!
    private let status = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 11 / 255, green: 15 / 255, blue: 13 / 255, alpha: 1)

        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        config.limitsNavigationsToAppBoundDomains = true
        config.allowsInlineMediaPlayback = true
        config.defaultWebpagePreferences.allowsContentJavaScript = true

        let controller = config.userContentController
        controller.add(self, name: "pinwraith")
        config.userContentController = controller

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.allowsBackForwardNavigationGestures = false
        webView.scrollView.bounces = true
        webView.isOpaque = false
        webView.backgroundColor = view.backgroundColor
        webView.scrollView.backgroundColor = view.backgroundColor
        webView.translatesAutoresizingMaskIntoConstraints = false
        if #available(iOS 16.4, *) {
            webView.isInspectable = true
        }
        self.webView = webView
        view.addSubview(webView)

        status.text = "Opening PinWraith…"
        status.textColor = UIColor(red: 0x7E / 255, green: 0xE0 / 255, blue: 0xC8 / 255, alpha: 1)
        status.font = UIFont.preferredFont(forTextStyle: .footnote)
        status.textAlignment = .center
        status.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(status)

        NSLayoutConstraint.activate([
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            webView.topAnchor.constraint(equalTo: view.topAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            status.centerXAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerXAnchor),
            status.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16)
        ])

        NotificationCenter.default.addObserver(self, selector: #selector(importArrived), name: ImportStore.didReceiveFile, object: nil)
        webView.load(URLRequest(url: Self.pwaURL))
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
        webView?.configuration.userContentController.removeScriptMessageHandler(forName: "pinwraith")
    }

    @objc private func importArrived() {
        Haptics.play(.success)
        // The PWA is notified only when its same-origin bridge posts pollImport.
        // Native code does not inject a script, so CSP remains script-src 'self'.
    }

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard message.name == "pinwraith" else { return }
        let body = message.body as? [String: Any] ?? [:]
        let type = (body["type"] as? String) ?? ""

        switch type {
        case "haptic":
            let raw = (body["kind"] as? String) ?? "confirm"
            Haptics.play(HapticKind(rawValue: raw) ?? .confirm)
        case "pollImport":
            reply(to: message, payload: ["ok": true, "files": ImportStore.shared.pendingImports()])
        case "readImport":
            let name = (body["name"] as? String) ?? ""
            if let file = ImportStore.shared.readAndRemove(named: name) {
                reply(to: message, payload: [
                    "ok": true,
                    "name": file.filename,
                    "mime": file.mime,
                    "base64": file.data.base64EncodedString()
                ])
            } else {
                reply(to: message, payload: ["ok": false, "error": "not_found"])
            }
        default:
            break
        }
    }

    /// Replies through a page-provided callback name only. No injected script.
    private func reply(to message: WKScriptMessage, payload: [String: Any]) {
        guard
            let callback = (message.body as? [String: Any])?["callback"] as? String,
            callback.hasPrefix("pinwraith_"),
            callback.allSatisfy({ $0.isLetter || $0.isNumber || $0 == "_" }),
            let data = try? JSONSerialization.data(withJSONObject: payload),
            let json = String(data: data, encoding: .utf8)
        else { return }
        let js = "window.\(callback) && window.\(callback)(\(json))"
        webView.evaluateJavaScript(js, completionHandler: nil)
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        status.isHidden = true
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        status.isHidden = false
        status.text = "Could not load PinWraith. Check the network and try again."
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        status.isHidden = false
        status.text = "Could not load PinWraith. Check the network and try again."
    }

    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction,
        decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
    ) {
        guard let url = navigationAction.request.url else {
            decisionHandler(.cancel)
            return
        }
        if isInPWAScope(url) || url.scheme == "about" || url.scheme == "blob" || url.scheme == "data" {
            decisionHandler(.allow)
            return
        }
        if let scheme = url.scheme, ["http", "https"].contains(scheme) {
            UIApplication.shared.open(url)
        }
        decisionHandler(.cancel)
    }

    private func isInPWAScope(_ url: URL) -> Bool {
        guard let host = url.host else { return false }
        if host == Self.pwaHost && url.path.hasPrefix(Self.pwaPathPrefix) { return true }
        return false
    }
}
