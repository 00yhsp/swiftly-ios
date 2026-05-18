import FeedInterface

struct FetchFeedVideosUseCaseImpl: FetchFeedVideosUseCase {
    private let repository: any FeedRepository

    init(repository: any FeedRepository) {
        self.repository = repository
    }

    func execute() async throws -> [FeedVideo] {
        try await repository.fetchFeed(size: 20, cursor: nil).items
    }
}
