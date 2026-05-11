import CoreDomain
import FeedInterface
import Foundation
import ReactorKit
import RxSwift

final class FeedReactor: Reactor {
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

    let initialState = State()

    private let fetchFeedVideosUseCase: any FetchFeedVideosUseCase
    private weak var listener: FeedListener?

    init(
        fetchFeedVideosUseCase: any FetchFeedVideosUseCase,
        listener: FeedListener?
    ) {
        self.fetchFeedVideosUseCase = fetchFeedVideosUseCase
        self.listener = listener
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

