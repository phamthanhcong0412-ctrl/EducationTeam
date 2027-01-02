# Học cùng cô — SwiftUI Redesign (3 màn hình cốt lõi)

Thư mục này chứa bản triển khai **SwiftUI native** cho 3 màn hình chủ chốt để duyệt thị giác trước khi mở rộng các màn hình còn lại (`Onboarding`, `Khám phá`, `Hồ sơ giáo viên`, `Thư viện`, `Cá nhân`, `Nhóm học`).

> **Thư mục UIKit cũ vẫn được giữ nguyên** tại `../EducationApp/` để không làm hỏng CI/Appetize build hiện có.

## Nguồn thiết kế & môi trường kiểm chứng

- **Thiết kế tham chiếu:** Đã chuyển đổi trực tiếp theo 3 file HTML/Tailwind từ Google Stitch mà bạn gửi (`TrangChu.html`, `BoBaiGiang.html`, `ChiTietBaiHoc.html`): bảng màu mực xanh đậm `#27293F`, hồng phấn `#F5B7B8`, pastel môn học (`#FCECEE`, `#FEF8D4`, `#E3F7ED`, `#E6F5FA`), thanh tiến độ bạc hà `#8DE2B8`, font `Plus Jakarta Sans` + `Be Vietnam Pro`.
- **Biên dịch Xcode:** Môi trường Linux này **không có Xcode**, vì vậy các file SwiftUI trong thư mục này **chưa được chạy `xcodebuild`**. Vui lòng kiểm tra build trên macOS với Xcode 15+ (iOS 16+).

## Cấu trúc file

| File | Vai trò |
| --- | --- |
| `DesignTokens.swift` | Màu sắc Light/Dark từ Stitch (`#27293F`, `#F5B7B8`, `#8DE2B8`, pastel môn học), typography rounded + Dynamic Type, `InitialsAvatarView`, `SubjectBadgeView`, `LessonProgressBar`. |
| `CoreModels.swift` | Model (`Teacher`, `Course`, `Chapter`, `Lesson`, `Outline`, `Attachment`, `Exercise`, `LessonProgress`, `StudentProfile`, `StudyGroup`), `LearningRepository` (`MockLearningRepository` + `RemoteLearningRepository`), `LearningStore` lưu `UserDefaults`. |
| `HomeView.swift` | **Trang chủ**: Lời chào + đổi lớp, Hero banner ("Tiếp tục học" hoặc bài gợi ý theo lớp), tìm kiếm, lưới môn học thích ứng theo khối lớp, bài mới, card giáo viên gọn. |
| `CourseDetailView.swift` | **Bộ bài giảng**: Ảnh bìa, tên/ảnh cô giáo, tiến độ bộ bài, CTA thông minh ("Bắt đầu học"/"Học tiếp"), chương mở/thu gọn với hairline divider và trạng thái rõ. |
| `LessonDetailView.swift` | **Chi tiết bài học**: Quay lại & Lưu bài, khung video YouTube 16:9 chính thức (`youtube-nocookie.com/embed/`), nút "Đánh dấu đã học" tách riêng, 3 mục `Nội dung | Đề cương | Luyện tập`, sheet `PDFKit` + retry, điều hướng Bài trước/Bài sau. |

## Cách thêm vào project Xcode

1. Mở project trên macOS (Xcode 15+, Deployment Target iOS 16.0 trở lên).
2. Kéo toàn bộ thư mục `SwiftUIRedesign` vào target SwiftUI mới (hoặc tích hợp làm Entry View).
3. Trong `Assets.xcassets`, thêm bộ hình minh họa từ `/src/assets/images/` với tên:
   - `hero_study_banner`
   - `teacher_lan_portrait`
   - `cover_math_editorial`
   - `cover_vietnamese_editorial`
   - `cover_science_editorial`
   - `cover_english_editorial`
   *(Nếu chưa chép ảnh vào Assets, UI tự động hiển thị nền màu chủ đề cùng biểu tượng SF Symbols rõ ràng thay vì ô trống).*
4. Khởi tạo entry point:

```swift
@main
struct HocCungCoApp: App {
    @StateObject private var store = LearningStore()

    var body: some Scene {
        WindowGroup {
            TabView {
                HomeView(store: store)
                    .tabItem { Label("Trang chủ", systemImage: "house.fill") }
                Text("Khám phá (sẽ mở rộng sau khi duyệt 3 màn hình)")
                    .tabItem { Label("Khám phá", systemImage: "magnifyingglass") }
                Text("Thư viện (sẽ mở rộng sau khi duyệt 3 màn hình)")
                    .tabItem { Label("Thư viện", systemImage: "books.vertical.fill") }
                Text("Cá nhân (sẽ mở rộng sau khi duyệt 3 màn hình)")
                    .tabItem { Label("Cá nhân", systemImage: "person.fill") }
            }
            .tint(AppColor.primary)
            .task { await store.loadCatalog() }
        }
    }
}
```

## Giới hạn hiện tại

- Dữ liệu sử dụng `MockLearningRepository`; `RemoteLearningRepository` là khung sẵn chờ gắn URL backend chính thức (kiểm tra quyền truy cập tại server).
- Chưa có `youtubeVideoId` thật — UI hiển thị trạng thái chờ rõ ràng thay vì bịa mã video giả.
- Không có giỏ hàng, thanh toán, livestream, chat hay bảng xếp hạng.
