# Học cùng cô — Dự án iOS SwiftUI thuần (3 màn hình Stitch)

Ứng dụng iOS native được tổ chức trực tiếp trong cấu trúc thư mục gốc `EducationApp/` (theo base `SwiftBaseApp` của bạn), đã loại bỏ hoàn toàn các màn hình thừa và các file UIKit `.xib` cũ.

## 3 màn hình chính (theo Google Stitch HTML)

1. **Trang chủ (`View/Home/HomeView.swift`)** — Header gọn + dropdown đổi Lớp 1–6, tiêu đề lớn + ô tìm kiếm, thẻ nền mực đậm `#27293F` "Học tiếp cùng cô", lưới môn học pastel 2 cột kèm minh họa nét mực, danh sách dọc "Bài mới của cô".
2. **Bộ bài giảng (`View/Course/CourseDetailView.swift`)** — Header nền `#27293F` gọn, nút CTA hồng phấn `#F5B7B8` mở đúng bài đang học dở, danh sách chương thu gọn/mở rộng có số thứ tự tròn.
3. **Chi tiết bài học (`View/Lesson/LessonDetailView.swift`)** — Thanh điều hướng trên cùng (`Quay lại`, `Bài XX / YY`, `Lưu bài`), khung video 16:9 (`WKWebView` YouTube `youtube-nocookie.com` khi có `videoId` thật), 3 tab `Nội dung | Đề cương | Luyện tập`, xem trước PDF native bằng `PDFKit`, nút `Đánh dấu đã học` tách riêng khỏi thao tác mở bài.

## Cấu trúc thư mục

```text
EducationApp/
├── Application/
│   ├── EducationAppApp.swift       # @main SwiftUI App + NavigationStack
│   └── LaunchScreen.storyboard     # Màn hình chờ khởi động
├── Config/
│   └── AppTheme.swift              # Màu Light/Dark, font, khoảng cách, bo góc Stitch
├── Enum/
│   └── LearningEnums.swift         # ContentVisibility, LessonStatus, LessonTab...
├── Model/
│   └── LearningModels.swift        # Grade, Subject, Teacher, Course, Chapter, Lesson...
├── Resource/                       # Tài nguyên đa ngôn ngữ vi/en
├── Service/
│   └── LearningRepository.swift    # Giao thức Repository + dữ liệu mẫu + stub URLSession
├── Singleton/
│   └── LearningStore.swift         # @MainActor ObservableObject + UserDefaults
├── Utils/
│   └── LearningHelpers.swift       # Lấy chữ cái avatar, AccessControl, ProgressHelper
├── View/
│   ├── Components/
│   │   └── StitchComponents.swift  # Avatar, minh họa Canvas, PDFKit, YouTubeEmbed
│   ├── Home/HomeView.swift
│   ├── Course/CourseDetailView.swift
│   └── Lesson/LessonDetailView.swift
└── Info.plist
```

## Cách mở và chạy trên Xcode

1. Yêu cầu **Xcode 15+** trên macOS (target **iOS 16.0+**, **Swift 5.9**).
2. Sinh file `.xcodeproj`:
   ```bash
   cd ios/EducationApp
   xcodegen generate
   open EducationApp.xcodeproj
   ```
3. Chọn iPhone Simulator (ví dụ iPhone 16) và nhấn **Cmd + R** để chạy, **Cmd + U** để chạy Unit Tests.

> **Lưu ý trung thực:** Mã SwiftUI trong dự án này được viết trên môi trường Linux (không có Xcode/Simulator), vì vậy bạn cần đẩy code lên GitHub để workflow `macos-15` biên dịch hoặc mở bằng Xcode trên macOS để xác nhận compile và runtime.
