# Học cùng cô — Native SwiftUI iOS 17 Project

## 1. Phiên bản công cụ & Yêu cầu hệ thống
- **Minimum Deployment Target**: iOS 17.0 (iPhone & iPad thích ứng, Light Mode & Dark Mode, Dynamic Type, VoiceOver).
- **Khuyến nghị kiểm tra & biên dịch**: Xcode 16.0+, Swift 5.10+, iOS 17/18 Simulator.
- **Dependency ngoài**: Không sử dụng thư viện bên thứ ba (100% Apple native frameworks: SwiftUI, SwiftData, PDFKit, WebKit, AVFoundation, Security/Keychain).

## 2. Hướng dẫn mở và chạy trong Xcode
Từ thư mục `ios/HocCungCo`:

### Cách 1: Dùng XcodeGen (khuyến nghị)
```bash
brew install xcodegen
cd ios/HocCungCo
xcodegen generate
open HocCungCo.xcodeproj
```
Chọn scheme `HocCungCo` → chọn **iPhone 16** hoặc **iPad Air (iOS 17+)** → nhấn `Cmd + R` để chạy và `Cmd + U` để chạy Unit Test & UI Test.

### Cách 2: Tạo project thủ công trong Xcode
1. Mở Xcode → **File → New → Project → iOS App (SwiftUI, SwiftData)**, đặt tên `HocCungCo`, Deployment Target `17.0`.
2. Kéo các thư mục `App/`, `Core/`, `DesignSystem/`, `Models/`, `Data/`, `Services/`, `Features/` vào target `HocCungCo`.
3. Thêm `Tests/HocCungCoTests.swift` vào Unit Test target và `Tests/HocCungCoUITests.swift` vào UI Test target.

## 3. Chuyển từ MockRepository sang API thật (RemoteRepository)
Mở `/ios/HocCungCo/Core/AppConfig.swift` và đổi cấu hình tại một điểm duy nhất:
```swift
public static let production = AppConfig(
    apiBaseURL: URL(string: "https://api.yourdomain.vn/v1")!,
    dataSourceMode: .remote
)
```
Và truyền `AppConfig.production` vào `AppStore(config: .production, modelContext: ...)` trong `HocCungCoApp.swift`. Token xác thực được lưu trong `KeychainStore` (không hardcode secret/token trong mã nguồn).

## 4. Lưu ý kiểm thử môi trường & Checklist thủ công trên Simulator
> Môi trường chạy hiện tại là Linux container (không có macOS / Xcode), do đó chưa thể chạy lệnh `xcodebuild` / iOS Simulator thực tế tại đây.

Checklist kiểm tra thủ công trên Xcode Simulator:
- [ ] Onboarding → Chọn lớp 1–6 → Vào Trang chủ không cần đăng nhập.
- [ ] Đổi lớp 1–2 → Kiểm tra nút lớn (58pt) và nút **Nghe hướng dẫn** (`AVSpeechSynthesizer` tiếng Việt).
- [ ] Đổi lớp 5–6 → Kiểm tra bố cục trưởng thành hơn, bài đã lưu không bị mất.
- [ ] Khám phá → Tìm kiếm, mở sheet Bộ lọc, xem tab Giáo viên, vào Hồ sơ giáo viên → Bộ bài giảng.
- [ ] Bài học lớp 3 (`l3-toan-1`) → Xem YouTube nhúng chính thức, Đề cương có cấu trúc, mở PDF bằng `PDFKit` (zoom + số trang), tải PDF và bật chế độ **Mất mạng** trong mục Phụ huynh để kiểm tra đọc offline.
- [ ] Làm đủ 3 dạng câu hỏi (Trắc nghiệm, Đúng/Sai, Ghép cặp chạm chọn) → Trả lời sai 2 lần liên tiếp để kiểm tra hiển thị Gợi ý.
- [ ] Vào Cá nhân → Nhập mã mời `LOP3A-2026` (hợp lệ), `HET-HAN-2025` (hết hạn), mã sai → Kiểm tra bài `groupOnly` xuất hiện sau khi tham gia.
- [ ] Tắt và mở lại app trên Simulator → Kiểm tra SwiftData khôi phục Thư viện và Tiến độ.

## 5. Các mục bắt buộc rà soát trước khi phát hành App Store (Kids Category & Bảo vệ trẻ em)
Ứng dụng bản demo **chưa tuyên bố** đã đáp ứng toàn bộ yêu cầu pháp lý. Trước khi phát hành chính thức cần rà soát:
1. **App Store Review Guidelines §1.3 (Kids Category)**: Kiểm tra kỹ Parental Gate cho mọi liên kết ngoài, xác nhận không có SDK quảng cáo/tracking bên thứ ba (IDFA/ATT), không có nút mua hàng ngoài luồng trẻ em.
2. **YouTube Terms of Service & Kids embed**: Xác minh quyền nhúng video của giáo viên, tuân thủ chính sách YouTube đối với nội dung dành cho trẻ em (Made for Kids) và không tải video về thiết bị.
3. **Chính sách quyền riêng tư & bảo vệ dữ liệu trẻ em**: Hoàn thiện Privacy Policy minh bạch (COPPA / quy định bảo vệ trẻ em tại Việt Nam), hạn chế tối đa PII, cấu hình App Privacy Nutrition Label trên App Store Connect.
4. **Phân quyền phía Backend**: Khi nối API thật, máy chủ bắt buộc kiểm tra `publicationStatus == published` và `allowedGroupIds` cho mọi endpoint `/lessons`, `/outlines`, `/attachments`.
5. **Thẩm định học liệu**: Rà soát chuyên môn toàn bộ câu hỏi, đáp án và đề cương thật trước khi cung cấp cho học sinh.
