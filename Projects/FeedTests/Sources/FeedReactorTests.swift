@testable import Feed
import FeedTesting
import RxSwift
import XCTest

final class FeedReactorTests: XCTestCase {
    private var disposeBag: DisposeBag!

    override func setUp() {
        super.setUp()
        disposeBag = DisposeBag()
    }

    override func tearDown() {
        disposeBag = nil
        super.tearDown()
    }

    func testViewDidLoadLoadsVideos() {
        let useCase = MockFetchFeedVideosUseCase(result: .success(FeedFixtures.videos))
        let reactor = FeedReactor(fetchFeedVideosUseCase: useCase, listener: nil)
        let expectation = expectation(description: "Feed videos loaded")

        reactor.state
            .map(\.videos)
            .filter { !$0.isEmpty }
            .take(1)
            .subscribe(onNext: { videos in
                XCTAssertEqual(videos, FeedFixtures.videos)
                expectation.fulfill()
            })
            .disposed(by: disposeBag)

        reactor.action.onNext(.viewDidLoad)

        wait(for: [expectation], timeout: 1.0)
    }
}
