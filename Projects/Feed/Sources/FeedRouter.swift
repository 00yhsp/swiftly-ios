import FeedInterface
import RIBs

final class FeedRouter: ViewableRouter<FeedInteractable, FeedViewControllable>, FeedRouting {
    override init(
        interactor: FeedInteractable,
        viewController: FeedViewControllable
    ) {
        super.init(interactor: interactor, viewController: viewController)
        interactor.router = self
    }
}

