import SwiftUI

public enum DesignTokens {
    // MARK: - Brand & Semantic Palette (Light + Dark Adaptive)
    public static let primary = Color(hex: "#4F63E6")
    public static let secondary = Color(hex: "#22A99A")
    public static let accent = Color(hex: "#FFCB66")

    public static let background = Color(
        UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? UIColor(red: 0.067, green: 0.082, blue: 0.141, alpha: 1) // #111524
                : UIColor(red: 0.969, green: 0.973, blue: 0.988, alpha: 1) // #F7F8FC
        }
    )

    public static let surface = Color(
        UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? UIColor(red: 0.102, green: 0.125, blue: 0.208, alpha: 1) // #1A2035
                : UIColor.white                                           // #FFFFFF
        }
    )

    public static let textPrimary = Color(
        UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? UIColor(red: 0.953, green: 0.961, blue: 0.992, alpha: 1) // #F3F5FD
                : UIColor(red: 0.125, green: 0.149, blue: 0.251, alpha: 1) // #202640
        }
    )

    public static let textSecondary = Color(
        UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? UIColor(red: 0.647, green: 0.682, blue: 0.784, alpha: 1) // #A5AEC8
                : UIColor(red: 0.408, green: 0.439, blue: 0.537, alpha: 1) // #687089
        }
    )

    // MARK: - Spacing Scale (4, 8, 12, 16, 24, 32 pt)
    public enum Spacing {
        public static let xxs: CGFloat = 4
        public static let xs: CGFloat = 8
        public static let sm: CGFloat = 12
        public static let md: CGFloat = 16
        public static let lg: CGFloat = 24
        public static let xl: CGFloat = 32
    }

    // MARK: - Corner Radius (16–24 pt)
    public enum Radius {
        public static let md: CGFloat = 16
        public static let lg: CGFloat = 20
        public static let xl: CGFloat = 24
    }

    // MARK: - Minimum Touch Targets
    public static let minTouchTarget: CGFloat = 44
    public static func primaryButtonHeight(for band: GradeBand) -> CGFloat {
        band == .early ? 58 : 48
    }
}

public extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255.0
        let g = Double((int >> 8) & 0xFF) / 255.0
        let b = Double(int & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: 1)
    }
}
