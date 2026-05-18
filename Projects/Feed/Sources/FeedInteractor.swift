import FeedInterface
import ReactorKit
import RIBs
import RxSwift

protocol FeedInteractable: Interactable {
    var router: FeedRouting? { get set }
    var listener: FeedListener? { get set }
}

protocol FeedPresentable: Presentable {
    var listener: FeedPresentableListener? { get set }
}

protocol FeedPresentableListener: AnyObject {}

final class FeedInteractor: PresentableInteractor<FeedPresentable>, FeedInteractable, FeedPresentableListener, Reactor {
    enum Action: Equatable {
        case viewDidLoad
        case reload
        case select(FeedVideo)
    }

    enum Mutation: Equatable {
        case setLoading(Bool)
        case setVideos([FeedVideo])
        case setErrorMessage(String?)
    }

    struct State: Equatable {
        var videos: [FeedVideo] = []
        var isLoading = false
        var errorMessage: String?
    }

    weak var router: FeedRouting?
    weak var listener: FeedListener?

    let initialState = State()

    private let fetchFeedVideosUseCase: any FetchFeedVideosUseCase

    init(
        presenter: FeedPresentable,
        fetchFeedVideosUseCase: any FetchFeedVideosUseCase
    ) {
        self.fetchFeedVideosUseCase = fetchFeedVideosUseCase
        super.init(presenter: presenter)
        presenter.listener = self
    }

    func mutate(action: Action) -> Observable<Mutation> {
        switch action {
        case .viewDidLoad, .reload:
            return Observable.concat([
                .just(.setLoading(true)),
                loadVideos(),
                .just(.setLoading(false))
            ])

        case let .select(video):
            listener?.feedDidSelect(video: video)
            return .empty()
        }
    }

    func reduce(state: State, mutation: Mutation) -> State {
        var nextState = state

        switch mutation {
        case let .setLoading(isLoading):
            nextState.isLoading = isLoading

        case let .setVideos(videos):
            nextState.videos = videos

        case let .setErrorMessage(message):
            nextState.errorMessage = message
        }

        return nextState
    }

    private func loadVideos() -> Observable<Mutation> {
        Observable.create { [fetchFeedVideosUseCase] observer in
            let observer = SendableObserver(observer)
            let task = Task {
                do {
                    let videos = try await fetchFeedVideosUseCase.execute()
                    guard !Task.isCancelled else { return }
                    observer.onNext(.setVideos(videos))
                    observer.onNext(.setErrorMessage(nil))
                    observer.onCompleted()
                } catch {
                    guard !Task.isCancelled else { return }
                    observer.onNext(.setErrorMessage(error.localizedDescription))
                    observer.onCompleted()
                }
            }

            return Disposables.create {
                task.cancel()
            }
        }
    }
}

private struct SendableObserver<Element>: @unchecked Sendable {
    private let observer: AnyObserver<Element>

    init(_ observer: AnyObserver<Element>) {
        self.observer = observer
    }

    func onNext(_ element: Element) {
        observer.onNext(element)
    }

    func onCompleted() {
        observer.onCompleted()
    }
}
