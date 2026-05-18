import CoreNetwork
import Feed
import FeedInterface
import Loggable
import RIBs
import UIKit

@Loggable
final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    private let rootComponent = AppRootComponent(dependency: AppRootDependency())
    private var feedRouting: FeedRouting?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }

        let feedRouting = FeedBuilder(dependency: rootComponent).build(withListener: self)
        self.feedRouting = feedRouting

        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = feedRouting.viewControllable.uiviewController
        window.makeKeyAndVisible()

        feedRouting.interactable.activate()

        self.window = window
    }
}

extension SceneDelegate: @MainActor FeedListener {
    func feedDidSelect(video: FeedVideo) {
        logger.notice("\(video.title, privacy: .public)")
    }
}

private final class AppRootDependency: Dependency {}

private final class AppRootComponent: Component<AppRootDependency>, FeedDependency {
    let networkClient = NetworkClient(
        baseURL: URL(string: "https://swiftly-api.00yhsp.com")!
    )
}
