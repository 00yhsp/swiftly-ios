import CoreDomain
import Feed
import FeedInterface
import RIBs
import UIKit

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

extension SceneDelegate: FeedListener {
    func feedDidSelect(video: FeedVideo) {
        // Video playback will be routed to a dedicated feature when it is introduced.
    }
}

private final class AppRootDependency: Dependency {}

private final class AppRootComponent: Component<AppRootDependency>, FeedDependency {
    let fetchFeedVideosUseCase: any FetchFeedVideosUseCase = AppFetchFeedVideosUseCase()
}

private struct AppFetchFeedVideosUseCase: FetchFeedVideosUseCase {
    func execute() async throws -> [FeedVideo] {
        [
            FeedVideo(
                id: FeedVideoID(rawValue: "wwdc-sample-1"),
                title: "Meet Swiftly",
                subtitle: "A short-form WWDC feed prototype",
                durationText: "1:24",
                thumbnailURL: nil,
                playbackURL: nil
            ),
            FeedVideo(
                id: FeedVideoID(rawValue: "wwdc-sample-2"),
                title: "UIKit, RIBs, and ReactorKit",
                subtitle: "Initial architecture skeleton",
                durationText: "2:08",
                thumbnailURL: nil,
                playbackURL: nil
            )
        ]
    }
}

