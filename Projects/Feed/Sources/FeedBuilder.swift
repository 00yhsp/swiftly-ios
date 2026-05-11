import CoreDomain
import FeedInterface
import RIBs

public final class FeedBuilder: Builder<FeedDependency>, FeedBuildable {
    public override init(dependency: FeedDependency) {
        super.init(dependency: dependency)
    }

    public func build(withListener listener: FeedListener?) -> FeedRouting {
        let component = FeedComponent(dependency: dependency)
        let viewController = FeedViewController()
        let reactor = FeedReactor(
            fetchFeedVideosUseCase: component.fetchFeedVideosUseCase,
            listener: listener
        )
        let interactor = FeedInteractor(presenter: viewController)

        viewController.reactor = reactor
        interactor.listener = listener

        return FeedRouter(
            interactor: interactor,
            viewController: viewController
        )
    }
}

final class FeedComponent: Component<FeedDependency> {
    var fetchFeedVideosUseCase: any FetchFeedVideosUseCase {
        dependency.fetchFeedVideosUseCase
    }
}

