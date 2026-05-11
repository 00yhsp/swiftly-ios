import CoreDomain

public enum FeedFixtures {
    public static let videos: [FeedVideo] = [
        FeedVideo(
            id: FeedVideoID(rawValue: "fixture-1"),
            title: "WWDC in 90 Seconds",
            subtitle: "A compact session highlight",
            durationText: "1:30",
            thumbnailURL: nil,
            playbackURL: nil
        ),
        FeedVideo(
            id: FeedVideoID(rawValue: "fixture-2"),
            title: "Explore UIKit Architecture",
            subtitle: "RIBs and ReactorKit setup",
            durationText: "2:12",
            thumbnailURL: nil,
            playbackURL: nil
        )
    ]
}

