public protocol FetchFeedVideosUseCase: Sendable {
    func execute() async throws -> [FeedVideo]
}

