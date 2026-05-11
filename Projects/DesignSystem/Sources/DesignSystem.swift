import UIKit

public enum DesignSystem {
    public enum Color {
        public static let background = UIColor.systemBackground
        public static let primaryText = UIColor.label
        public static let secondaryText = UIColor.secondaryLabel
        public static let cardBackground = UIColor.secondarySystemBackground
    }

    public enum Spacing {
        public static let small: CGFloat = 8
        public static let medium: CGFloat = 12
        public static let large: CGFloat = 16
    }
}

