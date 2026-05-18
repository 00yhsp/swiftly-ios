import CoreNetwork
import RIBs

public protocol FeedDependency: Dependency {
    var networkClient: NetworkClient { get }
}

public protocol FeedListener: AnyObject {
    func feedDidSelect(video: FeedVideo)
}

public protocol FeedRouting: ViewableRouting {}

@MainActor
public protocol FeedBuildable: Buildable {
    func build(withListener listener: FeedListener?) -> FeedRouting
}
