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
    public let subtitle: String
    public let durationText: String
    public let thumbnailURL: URL?
    public let playbackURL: URL?

    public init(
        id: FeedVideoID,
        title: String,
        subtitle: String,
        durationText: String,
        thumbnailURL: URL?,
        playbackURL: URL?
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.durationText = durationText
        self.thumbnailURL = thumbnailURL
        self.playbackURL = playbackURL
    }
}

