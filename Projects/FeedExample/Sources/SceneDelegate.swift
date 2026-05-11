import CoreDomain
import Feed
import FeedInterface
import FeedTesting
import RIBs
import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    private let rootComponent = FeedExampleRootComponent(dependency: FeedExampleRootDependency())
    private var feedRouting: FeedRouting?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }

        let feedRouting = FeedBuilder(dependency: rootComponent).build(withListener: self)
        self.feedRouting = feedRouting

        let navigationController = UINavigationController(
            rootViewController: feedRouting.viewControllable.uiviewController
        )
        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = navigationController
        window.makeKeyAndVisible()

        feedRouting.interactable.activate()

        self.window = window
    }
}

extension SceneDelegate: FeedListener {
    func feedDidSelect(video: FeedVideo) {}
}

private final class FeedExampleRootDependency: Dependency {}

private final class FeedExampleRootComponent: Component<FeedExampleRootDependency>, FeedDependency {
    let fetchFeedVideosUseCase: any FetchFeedVideosUseCase = MockFetchFeedVideosUseCase()
}

