import CoreDomain
import RIBs

public protocol FeedDependency: Dependency {
    var fetchFeedVideosUseCase: any FetchFeedVideosUseCase { get }
}

public protocol FeedListener: AnyObject {
    func feedDidSelect(video: FeedVideo)
}

public protocol FeedRouting: ViewableRouting {}

public protocol FeedBuildable: Buildable {
    func build(withListener listener: FeedListener?) -> FeedRouting
}

