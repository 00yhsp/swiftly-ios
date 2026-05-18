import Kingfisher
import UIKit

public final class AsyncImageView: UIImageView {
    public var placeholderColor: UIColor? {
        didSet {
            backgroundColor = placeholderColor
        }
    }

    public override init(frame: CGRect) {
        super.init(frame: frame)
        configureView()
    }

    public convenience init() {
        self.init(frame: .zero)
    }

    @available(*, unavailable)
    public required init?(coder: NSCoder) {
        nil
    }

    public func setImage(
        with url: URL?,
        placeholder: UIImage? = nil
    ) {
        kf.cancelDownloadTask()
        image = placeholder

        guard let url else {
            return
        }

        kf.setImage(
            with: url,
            placeholder: placeholder,
            options: [
                .cacheOriginalImage,
                .transition(.fade(0.18))
            ]
        )
    }

    public func prepareForReuse() {
        kf.cancelDownloadTask()
        image = nil
    }

    private func configureView() {
        contentMode = .scaleAspectFill
        clipsToBounds = true
        backgroundColor = placeholderColor
    }
}
