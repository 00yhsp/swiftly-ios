import FeedInterface
import RIBs

protocol FeedInteractable: Interactable {
    var router: FeedRouting? { get set }
    var listener: FeedListener? { get set }
}

protocol FeedPresentable: Presentable {
    var listener: FeedPresentableListener? { get set }
}

protocol FeedPresentableListener: AnyObject {}

final class FeedInteractor: PresentableInteractor<FeedPresentable>, FeedInteractable, FeedPresentableListener {
    weak var router: FeedRouting?
    weak var listener: FeedListener?

    override init(presenter: FeedPresentable) {
        super.init(presenter: presenter)
        presenter.listener = self
    }
}

