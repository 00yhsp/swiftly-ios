import FeedInterface

public final class MockFetchFeedVideosUseCase: FetchFeedVideosUseCase, @unchecked Sendable {
    public enum Result {
        case success([FeedVideo])
        case failure(Error)
    }

    private let result: Result

    public init(result: Result = .success(FeedFixtures.videos)) {
        self.result = result
    }

    public func execute() async throws -> [FeedVideo] {
        switch result {
        case let .success(videos):
            return videos

        case let .failure(error):
            throw error
        }
    }
}
