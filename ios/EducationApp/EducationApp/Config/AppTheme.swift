import SwiftUI
import UIKit

/// Hệ thống thiết kế (Design System) trích xuất trực tiếp từ 3 màn HTML Google Stitch.
/// Hỗ trợ đầy đủ cả chế độ Sáng (Light) và Tối (Dark) bằng màu thích ứng (`UIColor`).
enum AppTheme {
    // MARK: - Màu thương hiệu & điểm nhấn (Stitch Palette)

    /// Xanh mực đậm (#27293F) — dùng cho thẻ "Học tiếp cùng cô" và header "Bộ bài giảng".
    static let inkNavy = Color(hex: "#27293F")

    /// Nền thẻ mực khi ở chế độ tối (#1D2036).
    static let cardDark = adaptive(light: "#27293F", dark: "#1D2036")

    /// Hồng phấn (#F5B7B8) — CTA nổi bật trên nền tối, avatar chữ cái và điểm nhấn môn Toán.
    static let blushPink = Color(hex: "#F5B7B8")

    /// Xanh bạc hà (#8DE2B8) — thanh tiến độ học tập và điểm nhấn môn Khoa học.
    static let mint = Color(hex: "#8DE2B8")

    /// Vàng bơ (#F9E368) — minh họa môn Tiếng Việt và cảnh báo nhẹ.
    static let butterYellow = Color(hex: "#F9E368")

    /// Xanh trời nhạt (#AEE0ED) — minh họa môn Tập viết.
    static let skyPastel = Color(hex: "#AEE0ED")

    /// Đỏ san hô nhẹ (#F26D5B) — chi tiết phụ trong minh họa.
    static let coralAccent = Color(hex: "#F26D5B")

    // MARK: - Màu nền & chữ thích ứng Light / Dark

    /// Nền màn hình chính.
    static let background = adaptive(light: "#FFFFFF", dark: "#141625")

    /// Nền bề mặt thẻ/sheet.
    static let surface = adaptive(light: "#FFFFFF", dark: "#1C1F33")

    /// Nền ô tìm kiếm, nút phụ, thanh tab chuyển mục.
    static let surfaceLow = adaptive(light: "#F2F2F4", dark: "#23263B")

    /// Nền khi nhấn giữ hoặc focus.
    static let surfaceHigh = adaptive(light: "#E8E8EC", dark: "#2E324C")

    /// Màu chữ chính.
    static let textPrimary = adaptive(light: "#27293F", dark: "#F4F4F8")

    /// Màu chữ phụ / mô tả.
    static let textSecondary = adaptive(light: "#5A5D72", dark: "#A7ABBE")

    /// Màu chữ phụ trên nền mực đậm (#D4D4DC).
    static let textOnDarkMuted = Color(hex: "#D4D4DC")

    /// Đường kẻ phân cách mảnh (hairline).
    static let hairline = adaptive(light: "#E6E6EB", dark: "#2F334D")

    /// Trạng thái trả lời đúng.
    static let success = adaptive(light: "#246B58", dark: "#8DE2B8")

    /// Trạng thái trả lời chưa đúng.
    static let warning = adaptive(light: "#847030", dark: "#F9E368")

    // MARK: - Nền pastel theo từng môn học

    static let mathTint = adaptive(light: "#FCECEE", dark: "#34252C")
    static let vietnameseTint = adaptive(light: "#FEF8D4", dark: "#312E1F")
    static let scienceTint = adaptive(light: "#E3F7ED", dark: "#1D3028")
    static let writingTint = adaptive(light: "#E6F5FA", dark: "#1E2E36")

    /// Trả về màu nền pastel ứng với mã môn học.
    static func subjectTint(for subjectId: String) -> Color {
        switch subjectId {
        case "math":
            return mathTint
        case "vietnamese":
            return vietnameseTint
        case "science":
            return scienceTint
        default:
            return writingTint
        }
    }

    /// Trả về màu nhấn phụ (chấm tròn / mảng màu trong minh họa) theo môn học.
    static func subjectAccent(for subjectId: String) -> Color {
        switch subjectId {
        case "math":
            return blushPink
        case "vietnamese":
            return butterYellow
        case "science":
            return mint
        default:
            return skyPastel
        }
    }

    // MARK: - Khoảng cách & Bo góc chuẩn Stitch

    static let pageMargin: CGFloat = 20
    static let sectionSpacing: CGFloat = 28
    static let radiusSmall: CGFloat = 8
    static let radiusDefault: CGFloat = 12
    static let radiusMedium: CGFloat = 14
    static let radiusLarge: CGFloat = 18

    // MARK: - Hàm hỗ trợ màu

    /// Tạo `Color` tự động đổi theo giao diện Sáng / Tối của hệ thống.
    static func adaptive(light: String, dark: String) -> Color {
        Color(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(hex: dark)
                : UIColor(hex: light)
        })
    }
}

/// Kiểu chữ chuẩn hóa theo tỉ lệ Stitch.
/// Dùng phông hệ thống bo nhẹ (`rounded`) để chạy mượt ngay không cần đóng gói thêm file `.ttf`.
/// Nếu muốn giống tuyệt đối web, bạn có thể nhúng `Plus Jakarta Sans` & `Be Vietnam Pro` vào `Info.plist`.
enum AppFont {
    static func display(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }

    static func body(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .default)
    }
}

extension Color {
    /// Khởi tạo `Color` từ chuỗi mã hex 6 ký tự (ví dụ: `"#27293F"`).
    init(hex: String) {
        self.init(uiColor: UIColor(hex: hex))
    }
}

extension UIColor {
    /// Khởi tạo `UIColor` từ chuỗi mã hex 6 ký tự.
    convenience init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)
        let r = CGFloat((value >> 16) & 0xFF) / 255.0
        let g = CGFloat((value >> 8) & 0xFF) / 255.0
        let b = CGFloat(value & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b, alpha: 1.0)
    }
}
