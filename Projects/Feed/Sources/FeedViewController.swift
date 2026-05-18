import FeedInterface
import ReactorKit
import RIBs
import RxSwift
import Shared
import UIKit

protocol FeedViewControllable: ViewControllable {}

final class FeedViewController: UIViewController, @MainActor FeedPresentable, @MainActor FeedViewControllable, @MainActor View {
    typealias Reactor = FeedInteractor

    weak var listener: FeedPresentableListener?
    var disposeBag = DisposeBag()

    var uiviewController: UIViewController { self }

    private let feedView = FeedView()
    private var videos: [FeedVideo] = []

    override func loadView() {
        view = feedView
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        configureView()
        reactor?.action.onNext(.viewDidLoad)
    }

    func bind(reactor: FeedInteractor) {
        feedView.refreshControl.addTarget(self, action: #selector(didPullToRefresh), for: .valueChanged)

        reactor.state
            .map(\.videos)
            .distinctUntilChanged()
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] videos in
                self?.videos = videos
                self?.feedView.tableView.reloadData()
            })
            .disposed(by: disposeBag)

        reactor.state
            .map(\.isLoading)
            .distinctUntilChanged()
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] isLoading in
                self?.setLoading(isLoading)
            })
            .disposed(by: disposeBag)

        reactor.state
            .map(\.errorMessage)
            .distinctUntilChanged()
            .compactMap { $0 }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] message in
                self?.presentError(message)
            })
            .disposed(by: disposeBag)
    }

    private func configureView() {
        title = "Swiftly"
        feedView.tableView.dataSource = self
        feedView.tableView.delegate = self
    }

    private func setLoading(_ isLoading: Bool) {
        feedView.setLoading(isLoading, hasItems: !videos.isEmpty)
    }

    private func presentError(_ message: String) {
        let alert = UIAlertController(title: "Unable to Load Feed", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    @objc private func didPullToRefresh() {
        reactor?.action.onNext(.reload)
    }
}

extension FeedViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        videos.count
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: FeedVideoCell.reuseIdentifier,
            for: indexPath
        ) as? FeedVideoCell else {
            return UITableViewCell()
        }

        cell.configure(with: videos[indexPath.row])
        return cell
    }
}

extension FeedViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        reactor?.action.onNext(.select(videos[indexPath.row]))
    }
}
