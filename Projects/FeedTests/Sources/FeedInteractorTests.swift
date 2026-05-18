@testable import Feed
import FeedInterface
import FeedTesting
import RxSwift
import XCTest

final class FeedInteractorTests: XCTestCase {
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
        let interactor = FeedInteractor(
            presenter: FeedPresentableSpy(),
            fetchFeedVideosUseCase: useCase
        )
        let expectation = expectation(description: "Feed videos loaded")

        interactor.state
            .map(\.videos)
            .filter { !$0.isEmpty }
            .take(1)
            .subscribe(onNext: { videos in
                XCTAssertEqual(videos, FeedFixtures.videos)
                expectation.fulfill()
            })
            .disposed(by: disposeBag)

        interactor.action.onNext(.viewDidLoad)

        wait(for: [expectation], timeout: 1.0)
    }

    func testSelectVideoNotifiesListener() {
        let listener = FeedListenerSpy()
        let interactor = FeedInteractor(
            presenter: FeedPresentableSpy(),
            fetchFeedVideosUseCase: MockFetchFeedVideosUseCase()
        )
        let video = FeedFixtures.videos[0]

        interactor.listener = listener
        interactor.action.onNext(.select(video))

        XCTAssertEqual(listener.selectedVideo, video)
    }

    func testViewDidLoadFailureSetsErrorMessage() {
        let useCase = MockFetchFeedVideosUseCase(result: .failure(TestError.expected))
        let interactor = FeedInteractor(
            presenter: FeedPresentableSpy(),
            fetchFeedVideosUseCase: useCase
        )
        let expectation = expectation(description: "Feed error loaded")

        interactor.state
            .map(\.errorMessage)
            .compactMap { $0 }
            .take(1)
            .subscribe(onNext: { message in
                XCTAssertFalse(message.isEmpty)
                expectation.fulfill()
            })
            .disposed(by: disposeBag)

        interactor.action.onNext(.viewDidLoad)

        wait(for: [expectation], timeout: 1.0)
    }
}

private final class FeedPresentableSpy: FeedPresentable {
    weak var listener: FeedPresentableListener?
}

private final class FeedListenerSpy: FeedListener {
    private(set) var selectedVideo: FeedVideo?

    func feedDidSelect(video: FeedVideo) {
        selectedVideo = video
    }
}

private enum TestError: Error {
    case expected
}
