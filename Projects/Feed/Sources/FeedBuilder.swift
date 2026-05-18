import FeedInterface
import RIBs

public final class FeedBuilder: Builder<FeedDependency>, FeedBuildable {
    public override init(dependency: FeedDependency) {
        super.init(dependency: dependency)
    }

    @MainActor
    public func build(withListener listener: FeedListener?) -> FeedRouting {
        let component = FeedComponent(dependency: dependency)
        let viewController = FeedViewController()
        let interactor = FeedInteractor(
            presenter: viewController,
            fetchFeedVideosUseCase: component.fetchFeedVideosUseCase
        )

        viewController.reactor = interactor
        interactor.listener = listener

        return FeedRouter(
            interactor: interactor,
            viewController: viewController
        )
    }
}

final class FeedComponent: Component<FeedDependency> {
    var fetchFeedVideosUseCase: any FetchFeedVideosUseCase {
        FetchFeedVideosUseCaseImpl(
            repository: FeedRepositoryImpl(
                networkClient: dependency.networkClient
            )
        )
    }
}
