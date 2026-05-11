import CoreDomain
import DesignSystem
import ReactorKit
import RIBs
import RxSwift
import UIKit

protocol FeedViewControllable: ViewControllable {}

final class FeedViewController: UIViewController, FeedPresentable, FeedViewControllable, View {
    typealias Reactor = FeedReactor

    weak var listener: FeedPresentableListener?
    var disposeBag = DisposeBag()

    var uiviewController: UIViewController { self }

    private let tableView = UITableView(frame: .zero, style: .plain)
    private let refreshControl = UIRefreshControl()
    private let activityIndicator = UIActivityIndicatorView(style: .large)
    private var videos: [FeedVideo] = []

    override func viewDidLoad() {
        super.viewDidLoad()

        configureView()
        configureLayout()
        reactor?.action.onNext(.viewDidLoad)
    }

    func bind(reactor: FeedReactor) {
        refreshControl.addTarget(self, action: #selector(didPullToRefresh), for: .valueChanged)

        reactor.state
            .map(\.videos)
            .distinctUntilChanged()
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] videos in
                self?.videos = videos
                self?.tableView.reloadData()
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
        view.backgroundColor = DesignSystem.Color.background

        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(FeedVideoCell.self, forCellReuseIdentifier: FeedVideoCell.reuseIdentifier)
        tableView.rowHeight = 96
        tableView.separatorInset = UIEdgeInsets(top: 0, left: 80, bottom: 0, right: 16)
        tableView.refreshControl = refreshControl
        tableView.backgroundColor = DesignSystem.Color.background

        activityIndicator.hidesWhenStopped = true
    }

    private func configureLayout() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(tableView)
        view.addSubview(activityIndicator)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    private func setLoading(_ isLoading: Bool) {
        if isLoading && videos.isEmpty {
            activityIndicator.startAnimating()
        } else {
            activityIndicator.stopAnimating()
        }

        if !isLoading {
            refreshControl.endRefreshing()
        }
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

private final class FeedVideoCell: UITableViewCell {
    static let reuseIdentifier = "FeedVideoCell"

    private let thumbnailView = UIView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let durationLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        configureView()
        configureLayout()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    func configure(with video: FeedVideo) {
        titleLabel.text = video.title
        subtitleLabel.text = video.subtitle
        durationLabel.text = video.durationText
    }

    private func configureView() {
        backgroundColor = DesignSystem.Color.background
        selectionStyle = .default

        thumbnailView.backgroundColor = DesignSystem.Color.cardBackground
        thumbnailView.layer.cornerRadius = 6
        thumbnailView.clipsToBounds = true

        titleLabel.font = .preferredFont(forTextStyle: .headline)
        titleLabel.textColor = DesignSystem.Color.primaryText
        titleLabel.numberOfLines = 2

        subtitleLabel.font = .preferredFont(forTextStyle: .subheadline)
        subtitleLabel.textColor = DesignSystem.Color.secondaryText
        subtitleLabel.numberOfLines = 1

        durationLabel.font = .preferredFont(forTextStyle: .caption1)
        durationLabel.textColor = DesignSystem.Color.secondaryText
        durationLabel.textAlignment = .right
    }

    private func configureLayout() {
        [thumbnailView, titleLabel, subtitleLabel, durationLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }

        NSLayoutConstraint.activate([
            thumbnailView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: DesignSystem.Spacing.large),
            thumbnailView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            thumbnailView.widthAnchor.constraint(equalToConstant: 52),
            thumbnailView.heightAnchor.constraint(equalToConstant: 52),

            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: DesignSystem.Spacing.medium),
            titleLabel.leadingAnchor.constraint(equalTo: thumbnailView.trailingAnchor, constant: DesignSystem.Spacing.medium),
            titleLabel.trailingAnchor.constraint(equalTo: durationLabel.leadingAnchor, constant: -DesignSystem.Spacing.medium),

            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -DesignSystem.Spacing.large),
            subtitleLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -DesignSystem.Spacing.medium),

            durationLabel.topAnchor.constraint(equalTo: titleLabel.topAnchor),
            durationLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -DesignSystem.Spacing.large),
            durationLabel.widthAnchor.constraint(equalToConstant: 48)
        ])
    }
}

