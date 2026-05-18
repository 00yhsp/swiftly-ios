import Foundation

public struct FeedVideoID: Hashable, Sendable {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }
}

public struct FeedVideo: Equatable, Identifiable, Sendable {
    public let id: FeedVideoID
    public let title: String
    public let summary: String
    public let hasCodeBlocks: Bool
    public let durationText: String
    public let thumbnailURL: URL?
    public let playbackURL: URL?

    public init(
        id: FeedVideoID,
        title: String,
        summary: String,
        hasCodeBlocks: Bool,
        durationText: String,
        thumbnailURL: URL?,
        playbackURL: URL?
    ) {
        self.id = id
        self.title = title
        self.summary = summary
        self.hasCodeBlocks = hasCodeBlocks
        self.durationText = durationText
        self.thumbnailURL = thumbnailURL
        self.playbackURL = playbackURL
    }
}
