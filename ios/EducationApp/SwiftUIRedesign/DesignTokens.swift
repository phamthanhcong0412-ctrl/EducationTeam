import SwiftUI
import UIKit

// MARK: - Design System Tokens ("Học cùng cô" — đồng bộ từ thiết kế Stitch)
// Bảng màu pastel + mực xanh đậm #27293F, tương phản rõ, hỗ trợ Light/Dark & Dynamic Type.

public enum AppColor {
    public static let primary = Color.adaptive(light: 0x27293F, dark: 0xF5B7B8)
    public static let ink = Color(hex: 0x27293F)
    public static let inkCard = Color.adaptive(light: 0x27293F, dark: 0x1D2036)
    public static let onInk = Color.white
    public static let blush = Color(hex: 0xF5B7B8)
    public static let butter = Color(hex: 0xF9E368)
    public static let mint = Color(hex: 0x8DE2B8)
    public static let sky = Color(hex: 0xAEE0ED)
    public static let coral = Color(hex: 0xF26D5B)

    public static let blushTint = Color.adaptive(light: 0xFCECEE, dark: 0x34252C)
    public static let sandTint = Color.adaptive(light: 0xFEF8D4, dark: 0x312E1F)
    public static let mintTint = Color.adaptive(light: 0xE3F7ED, dark: 0x1D3028)
    public static let skyTint = Color.adaptive(light: 0xE6F5FA, dark: 0x1E2E36)

    public static let background = Color.adaptive(light: 0xFFFFFF, dark: 0x141625)
    public static let surface = Color.adaptive(light: 0xFFFFFF, dark: 0x1C1F33)
    public static let surfaceLow = Color.adaptive(light: 0xF2F2F4, dark: 0x23263B)
    public static let surfaceHigh = Color.adaptive(light: 0xE8E8EC, dark: 0x2E324C)
    public static let textPrimary = Color.adaptive(light: 0x27293F, dark: 0xF4F4F8)
    public static let textSecondary = Color.adaptive(light: 0x5A5D72, dark: 0xA7ABBE)
    public static let outline = Color.adaptive(light: 0xD4D4DC, dark: 0x3B3F5A)
    public static let hairline = Color.adaptive(light: 0xE6E6EB, dark: 0x2D3148)
    public static let success = Color.adaptive(light: 0x246B58, dark: 0x8DE2B8)
    public static let warning = Color.adaptive(light: 0x847030, dark: 0xF9E368)

    public static func subjectTint(for subjectId: String) -> Color {
        switch subjectId {
        case "math": return blushTint
        case "vietnamese", "literature": return sandTint
        case "science": return mintTint
        default: return skyTint
        }
    }

    public static func subjectAccent(for subjectId: String) -> Color {
        switch subjectId {
        case "math": return blush
        case "vietnamese", "literature": return butter
        case "science": return mint
        default: return sky
        }
    }
}

public enum AppRadius {
    public static let sm: CGFloat = 8
    public static let control: CGFloat = 12
    public static let md: CGFloat = 14
    public static let lg: CGFloat = 18
    public static let xl: CGFloat = 24
}

public enum AppSpacing {
    public static let xs: CGFloat = 4
    public static let sm: CGFloat = 8
    public static let md: CGFloat = 12
    public static let lg: CGFloat = 16
    public static let page: CGFloat = 20
    public static let section: CGFloat = 28
}

// MARK: - Helpers

public extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }

    static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(
                red: CGFloat((hex >> 16) & 0xFF) / 255.0,
                green: CGFloat((hex >> 8) & 0xFF) / 255.0,
                blue: CGFloat(hex & 0xFF) / 255.0,
                alpha: 1.0
            )
        })
    }
}

public func initials(from fullName: String) -> String {
    let cleaned = fullName
        .replacingOccurrences(of: "Cô ", with: "")
        .replacingOccurrences(of: "Thầy ", with: "")
        .split(separator: " ")
    guard let first = cleaned.first?.first else { return "C" }
    if cleaned.count == 1 {
        return String(cleaned[0].prefix(2)).uppercased()
    }
    let last = cleaned.last?.first ?? first
    return "\(first)\(last)".uppercased()
}

// MARK: - Grade Band

public enum GradeBand: String, Codable, CaseIterable {
    case early   // Lớp 1–2
    case middle  // Lớp 3–4
    case upper   // Lớp 5–6

    public static func from(gradeId: Int) -> GradeBand {
        switch gradeId {
        case 1...2: return .early
        case 3...4: return .middle
        default: return .upper
        }
    }
}

// MARK: - Reusable Primitives

public struct InitialsAvatarView: View {
    public let text: String
    public var size: CGFloat = 40

    public init(name: String, size: CGFloat = 40) {
        self.text = initials(from: name)
        self.size = size
    }

    public var body: some View {
        Text(text)
            .font(.system(size: size * 0.34, weight: .bold, design: .rounded))
            .foregroundColor(AppColor.ink)
            .frame(width: size, height: size)
            .background(AppColor.blush)
            .clipShape(Circle())
            .accessibilityHidden(true)
    }
}

public struct SubjectBadgeView: View {
    public let subjectId: String
    public let sfSymbol: String
    public var size: CGFloat = 48

    public init(subjectId: String, sfSymbol: String, size: CGFloat = 48) {
        self.subjectId = subjectId
        self.sfSymbol = sfSymbol
        self.size = size
    }

    public var body: some View {
        ZStack {
            Circle()
                .fill(AppColor.subjectAccent(for: subjectId))
                .frame(width: size * 0.52, height: size * 0.52)
                .offset(x: size * 0.08, y: -size * 0.06)
            Image(systemName: sfSymbol)
                .font(.system(size: size * 0.42, weight: .bold))
                .foregroundColor(AppColor.ink)
        }
        .frame(width: size, height: size)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.control, style: .continuous))
        .accessibilityHidden(true)
    }
}

public struct LessonProgressBar: View {
    public let value: Double
    public var trackColor: Color = AppColor.textSecondary.opacity(0.6)
    public var fillColor: Color = AppColor.mint

    public var body: some View {
        let clamped = min(1.0, max(0.0, value))
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(trackColor)
                Capsule()
                    .fill(fillColor)
                    .frame(width: max(0, proxy.size.width * clamped))
            }
        }
        .frame(height: 8)
    }
}

public struct EditorialEmptyStateView: View {
    public let systemImage: String
    public let title: String
    public let message: String
    public var actionTitle: String? = nil
    public var action: (() -> Void)? = nil

    public var body: some View {
        VStack(spacing: 12) {
            Image(systemName: systemImage)
                .font(.system(size: 26, weight: .semibold))
                .foregroundColor(AppColor.ink)
                .frame(width: 56, height: 56)
                .background(AppColor.blushTint)
                .clipShape(RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous))

            Text(title)
                .font(.system(.headline, design: .rounded).weight(.bold))
                .foregroundColor(AppColor.textPrimary)
                .multilineTextAlignment(.center)

            Text(message)
                .font(.subheadline)
                .foregroundColor(AppColor.textSecondary)
                .multilineTextAlignment(.center)

            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(AppColor.ink)
                    .padding(.horizontal, 18)
                    .frame(minHeight: 42)
                    .background(AppColor.blush)
                    .clipShape(Capsule())
                    .padding(.top, 4)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(AppColor.surfaceLow)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous))
    }
}
