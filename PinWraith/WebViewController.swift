import UIKit
import WebKit

/// Loads the live PinWraith PWA in a WKWebView and bridges native haptics, file imports,
/// and the opt-in Apple HealthKit plugin (`window.Capacitor.Plugins.PinWraithHealth`).
final class WebViewController: UIViewController, WKNavigationDelegate, WKScriptMessageHandler, WKScriptMessageHandlerWithReply, WKUIDelegate {
    static let pwaURL = URL(string: "https://majalen3.github.io/arsenal-pro-bowling/")!
    static let pwaHost = "majalen3.github.io"
    static let pwaPathPrefix = "/arsenal-pro-bowling"

    private static let healthShimJS = """
    (function(){
      if (window.Capacitor && window.Capacitor.Plugins && window.Capacitor.Plugins.PinWraithHealth) return;
      var call = function(method, args) {
        return window.webkit.messageHandlers.pinwraithHealth.postMessage({ method: method, args: args || {} });
      };
      window.Capacitor = window.Capacitor || { isNativePlatform: function(){ return true; }, getPlatform: function(){ return 'ios'; }, Plugins: {} };
      window.Capacitor.Plugins = window.Capacitor.Plugins || {};
      window.Capacitor.Plugins.PinWraithHealth = {
        isAvailable: function() { return call('isAvailable', {}); },
        requestPermissions: function(opts) { return call('requestPermissions', opts || {}); },
        readSessionWindow: function(opts) { return call('readSessionWindow', opts || {}); },
        writeBowlingWorkout: function(opts) { return call('writeBowlingWorkout', opts || {}); }
      };
    })();
    """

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
        controller.addScriptMessageHandler(self, contentWorld: .page, name: "pinwraithHealth")
        let shim = WKUserScript(source: Self.healthShimJS, injectionTime: .atDocumentStart, forMainFrameOnly: true)
        controller.addUserScript(shim)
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
        status.textColor = UIColor(red: 0x3F / 255, green: 0xE0 / 255, blue: 0xB0 / 255, alpha: 1)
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
        webView?.configuration.userContentController.removeScriptMessageHandler(forName: "pinwraithHealth", contentWorld: .page)
    }

    @objc private func importArrived() {
        Haptics.play(.success)
    }

    func userContentController(
        _ userContentController: WKUserContentController,
        didReceive message: WKScriptMessage,
        replyHandler: @escaping (Any?, String?) -> Void
    ) {
        guard message.name == "pinwraithHealth" else {
            replyHandler(nil, "unknown_handler")
            return
        }
        let body = message.body as? [String: Any] ?? [:]
        let method = (body["method"] as? String) ?? ""
        let args = (body["args"] as? [String: Any]) ?? [:]
        PinWraithHealthPlugin.shared.handle(method: method, args: args) { result in
            replyHandler(result, nil)
        }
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
