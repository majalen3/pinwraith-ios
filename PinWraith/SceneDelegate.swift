import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: windowScene)
        window.tintColor = UIColor(red: 0x3F / 255, green: 0xE0 / 255, blue: 0xB0 / 255, alpha: 1)
        window.rootViewController = WebViewController()
        window.makeKeyAndVisible()
        self.window = window

        for context in connectionOptions.urlContexts {
            ImportStore.shared.ingest(url: context.url)
        }
        for item in connectionOptions.userActivities {
            if let url = item.webpageURL {
                ImportStore.shared.ingest(url: url)
            }
        }
    }

    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        for context in URLContexts {
            ImportStore.shared.ingest(url: context.url)
        }
        NotificationCenter.default.post(name: ImportStore.didReceiveFile, object: nil)
    }

    func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
        if let url = userActivity.webpageURL {
            ImportStore.shared.ingest(url: url)
            NotificationCenter.default.post(name: ImportStore.didReceiveFile, object: nil)
        }
    }
}
