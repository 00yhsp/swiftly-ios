import DesignSystem
import FeedInterface
import UIKit

final class FeedVideoCell: UITableViewCell {
    private let thumbnailImageView = AsyncImageView()
    private let durationLabel = PaddingLabel(horizontalInset: 6, verticalInset: 3)
    private let titleLabel = UILabel()
    private let summaryLabel = UILabel()
    private let codeBadgeLabel = PaddingLabel(horizontalInset: 8, verticalInset: 4)

    private var summaryBottomConstraint: NSLayoutConstraint?
    private var codeBadgeBottomConstraint: NSLayoutConstraint?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        configureView()
        configureLayout()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        thumbnailImageView.prepareForReuse()
        codeBadgeLabel.isHidden = true
    }

    func configure(with video: FeedVideo) {
        titleLabel.text = video.title
        summaryLabel.text = video.summary
        durationLabel.text = video.durationText
        codeBadgeLabel.isHidden = !video.hasCodeBlocks
        summaryBottomConstraint?.isActive = !video.hasCodeBlocks
        codeBadgeBottomConstraint?.isActive = video.hasCodeBlocks
        thumbnailImageView.setImage(with: video.thumbnailURL)
    }

    private func configureView() {
        backgroundColor = DesignSystem.Color.background
        selectionStyle = .default

        thumbnailImageView.placeholderColor = DesignSystem.Color.cardBackground

        durationLabel.font = .preferredFont(forTextStyle: .caption2)
        durationLabel.textColor = .white
        durationLabel.backgroundColor = UIColor.black.withAlphaComponent(0.78)
        durationLabel.layer.cornerRadius = 4
        durationLabel.clipsToBounds = true
        durationLabel.adjustsFontForContentSizeCategory = true
        durationLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        durationLabel.setContentHuggingPriority(.required, for: .horizontal)

        titleLabel.font = .preferredFont(forTextStyle: .headline)
        titleLabel.textColor = DesignSystem.Color.primaryText
        titleLabel.numberOfLines = 2
        titleLabel.adjustsFontForContentSizeCategory = true

        summaryLabel.font = .preferredFont(forTextStyle: .subheadline)
        summaryLabel.textColor = DesignSystem.Color.secondaryText
        summaryLabel.numberOfLines = 2
        summaryLabel.adjustsFontForContentSizeCategory = true

        codeBadgeLabel.text = "코드 포함"
        codeBadgeLabel.font = .preferredFont(forTextStyle: .caption1)
        codeBadgeLabel.textColor = .systemBlue
        codeBadgeLabel.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.12)
        codeBadgeLabel.layer.cornerRadius = 6
        codeBadgeLabel.clipsToBounds = true
        codeBadgeLabel.adjustsFontForContentSizeCategory = true
        codeBadgeLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        codeBadgeLabel.setContentHuggingPriority(.required, for: .horizontal)
    }

    private func configureLayout() {
        [thumbnailImageView, durationLabel, titleLabel, summaryLabel, codeBadgeLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }

        summaryBottomConstraint = summaryLabel.bottomAnchor.constraint(
            equalTo: contentView.bottomAnchor,
            constant: -DesignSystem.Spacing.large
        )
        codeBadgeBottomConstraint = codeBadgeLabel.bottomAnchor.constraint(
            equalTo: contentView.bottomAnchor,
            constant: -DesignSystem.Spacing.large
        )

        NSLayoutConstraint.activate([
            thumbnailImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: DesignSystem.Spacing.medium),
            thumbnailImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: DesignSystem.Spacing.large),
            thumbnailImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -DesignSystem.Spacing.large),
            thumbnailImageView.heightAnchor.constraint(equalTo: thumbnailImageView.widthAnchor, multiplier: 9.0 / 16.0),

            durationLabel.trailingAnchor.constraint(equalTo: thumbnailImageView.trailingAnchor, constant: -DesignSystem.Spacing.small),
            durationLabel.bottomAnchor.constraint(equalTo: thumbnailImageView.bottomAnchor, constant: -DesignSystem.Spacing.small),

            titleLabel.topAnchor.constraint(equalTo: thumbnailImageView.bottomAnchor, constant: DesignSystem.Spacing.medium),
            titleLabel.leadingAnchor.constraint(equalTo: thumbnailImageView.leadingAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: thumbnailImageView.trailingAnchor),

            summaryLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: DesignSystem.Spacing.small),
            summaryLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            summaryLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),

            codeBadgeLabel.topAnchor.constraint(equalTo: summaryLabel.bottomAnchor, constant: DesignSystem.Spacing.small),
            codeBadgeLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor)
        ])
    }

}

private final class PaddingLabel: UILabel {
    private let horizontalInset: CGFloat
    private let verticalInset: CGFloat

    init(horizontalInset: CGFloat, verticalInset: CGFloat) {
        self.horizontalInset = horizontalInset
        self.verticalInset = verticalInset
        super.init(frame: .zero)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    override func drawText(in rect: CGRect) {
        super.drawText(in: rect.insetBy(dx: horizontalInset, dy: verticalInset))
    }

    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(
            width: size.width + horizontalInset * 2,
            height: size.height + verticalInset * 2
        )
    }
}
