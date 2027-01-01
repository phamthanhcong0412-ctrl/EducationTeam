import UIKit

extension UIColor {
    /// Initializes color from hex integer `0xRRGGBB`.
    convenience init(hex: UInt32, alpha: CGFloat = 1) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: alpha
        )
    }

    /// Initializes color from hex string `"#4F63E6"`.
    convenience init(hexString: String, alpha: CGFloat = 1) {
        let cleaned = hexString.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)
        self.init(hex: UInt32(value), alpha: alpha)
    }
}

/// Shared design tokens singleton matching SwiftBaseApp, customized with EducationApp Light/Dark palette.
final class AppColor {
    static let shared = AppColor()
    private init() {}

    // Brand
    let primary = UIColor(hex: 0x4F63E6)
    let primaryDark = UIColor(hex: 0x3A4CD0)
    let secondary = UIColor(hex: 0x22A99A)
    let accent = UIColor(hex: 0xFFCB66)

    // Text (Light + Dark adaptive)
    let textPrimary = UIColor { trait in
        trait.userInterfaceStyle == .dark ? UIColor(hex: 0xF3F5FD) : UIColor(hex: 0x202640)
    }
    let textSecondary = UIColor { trait in
        trait.userInterfaceStyle == .dark ? UIColor(hex: 0xA5AEC8) : UIColor(hex: 0x687089)
    }
    let textOnPrimary = UIColor.white

    // Background / Surface (Light + Dark adaptive)
    let background = UIColor { trait in
        trait.userInterfaceStyle == .dark ? UIColor(hex: 0x111524) : UIColor(hex: 0xF7F8FC)
    }
    let surface = UIColor { trait in
        trait.userInterfaceStyle == .dark ? UIColor(hex: 0x1A2035) : UIColor(hex: 0xFFFFFF)
    }
    let separator = UIColor { trait in
        trait.userInterfaceStyle == .dark ? UIColor(hex: 0x2B3352) : UIColor(hex: 0xE5E8F2)
    }

    // Status
    let danger = UIColor(hex: 0xE53935)
    let success = UIColor(hex: 0x22A99A)
    let warning = UIColor(hex: 0xF5A623)
    let disabled = UIColor(hex: 0xC7C7CC)
}
