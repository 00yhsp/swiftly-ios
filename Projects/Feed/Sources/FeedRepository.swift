import CoreNetwork
import FeedInterface
import Foundation

protocol FeedRepository: Sendable {
    func fetchFeed(size: Int, cursor: String?) async throws -> FeedPage
}

struct FeedPage: Equatable, Sendable {
    let items: [FeedVideo]
    let nextCursor: String?
    let hasNext: Bool
}

struct FeedRepositoryImpl: FeedRepository {
    private let networkClient: NetworkClient

    init(networkClient: NetworkClient) {
        self.networkClient = networkClient
    }

    func fetchFeed(size: Int, cursor: String?) async throws -> FeedPage {
        let response = try await networkClient.request(
            FeedEndpoint.feed(size: size, cursor: cursor),
            as: ShortFeedResponse.self
        )
        return response.toDomain()
    }
}

private enum FeedEndpoint: Endpoint {
    case feed(size: Int, cursor: String?)

    var path: String {
        switch self {
        case .feed:
            return "shorts/feed"
        }
    }

    var queryItems: [URLQueryItem] {
        switch self {
        case let .feed(size, cursor):
            var items = [
                URLQueryItem(name: "size", value: String(size))
            ]

            if let cursor {
                items.append(URLQueryItem(name: "cursor", value: cursor))
            }

            return items
        }
    }
}

private struct ShortFeedResponse: Decodable {
    let items: [ShortFeedItemResponse]
    let nextCursor: String?
    let hasNext: Bool

    private enum CodingKeys: String, CodingKey {
        case items
        case nextCursor = "next_cursor"
        case hasNext = "has_next"
    }

    func toDomain() -> FeedPage {
        FeedPage(
            items: items.map { $0.toDomain() },
            nextCursor: nextCursor,
            hasNext: hasNext
        )
    }
}

private struct ShortFeedItemResponse: Decodable {
    let id: Int64
    let title: String
    let summary: String
    let hasCodeBlocks: Bool
    let thumbnailURL: URL
    let videoURL: URL
    let durationSeconds: Int
    let createdAt: String

    private enum CodingKeys: String, CodingKey {
        case id
        case title
        case summary
        case hasCodeBlocks = "has_code_blocks"
        case thumbnailURL = "thumbnail_url"
        case videoURL = "video_url"
        case durationSeconds = "duration_seconds"
        case createdAt = "created_at"
    }

    func toDomain() -> FeedVideo {
        FeedVideo(
            id: FeedVideoID(rawValue: String(id)),
            title: title,
            summary: summary,
            hasCodeBlocks: hasCodeBlocks,
            durationText: durationSeconds.formattedDurationText,
            thumbnailURL: thumbnailURL,
            playbackURL: videoURL
        )
    }
}

private extension Int {
    var formattedDurationText: String {
        let minutes = self / 60
        let seconds = self % 60
        return "\(minutes):\(String(format: "%02d", seconds))"
    }
}
