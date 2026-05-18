import FeedInterface

public enum FeedFixtures {
    public static let videos: [FeedVideo] = [
        FeedVideo(
            id: FeedVideoID(rawValue: "fixture-1"),
            title: "WWDC in 90 Seconds",
            summary: "A compact session highlight",
            hasCodeBlocks: true,
            durationText: "1:30",
            thumbnailURL: nil,
            playbackURL: nil
        ),
        FeedVideo(
            id: FeedVideoID(rawValue: "fixture-2"),
            title: "Explore UIKit Architecture",
            summary: "RIBs and ReactorKit setup",
            hasCodeBlocks: false,
            durationText: "2:12",
            thumbnailURL: nil,
            playbackURL: nil
        )
    ]
}
