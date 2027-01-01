# EducationApp (Học cùng cô) — UIKit + XIB Native iOS Project (dựng theo SwiftBaseApp)

## 1. Kiến trúc bám sát `SwiftBaseApp`
Dự án iOS tại `ios/EducationApp` được xây dựng hoàn toàn bằng **UIKit + Interface Builder (`.xib`)** theo đúng khung xương `SwiftBaseApp` (`MVC + Service Layer`):
- **Application**: `AppDelegate` (tự kiểm tra load toàn bộ `.xib` trong `#if DEBUG`), `SceneDelegate` (Onboarding → `UITabBarController` 4 tab với 4 `UINavigationController` độc lập), `LaunchScreen.storyboard`.
- **Base**: `BaseViewController` (ẩn nav hệ thống, tự tính `statusBarHeight` cho nav bar vẽ trong XIB), `BaseViewController+Navigation` (`pushVC`/`presentVC`/`popVC`/`popToRoot`), `BaseNaviViewController`, `BaseListViewController`, `BaseFormViewController`, `BaseDataModel`, `Reusable` (`registerNibCell`/`dequeueCell`), `Array+Safe`, `BaseEntity`, `ServerRequest`, `ServerError`, `TokenAuthHandler`, `BaseServiceOutput`, `AppColor`, `BaseDialog`, `BasePopupViewController` (kèm `.xib`), `LoadingHUD`, `Toast`, `ImageLoader`, `UIViewController+Feedback`.
- **Service & Singleton**: `LearningService` (`class func` gọi qua `ServerRequest` + `HeaderService` + `ServerDataProvider`), `LearningStore`, `MockCatalog`, `AppUser`, `CacheUtils`, `CacheManager`, `PDFDocumentService`, `SpeechGuideService`.
- **100% màn hình & cell đều vẽ bằng `.xib`**:
  - Cells: `GradeChipCollectionViewCell`, `TeacherCardTableViewCell`, `LessonCardTableViewCell`, `AttachmentTableViewCell`, `ExerciseOptionTableViewCell`.
  - Screens: `OnboardingViewController`, `HomeViewController`, `ExploreViewController`, `LibraryViewController`, `ProfileViewController`, `TeacherProfileViewController`, `CourseDetailViewController`, `LessonDetailViewController`, `PDFReaderViewController`, `ExerciseViewController`, `JoinGroupViewController`, `ParentalGateViewController`, `BasePopupViewController`.

## 2. Cách mở & chạy trên Xcode (iOS 15.0+)
### Cách 1: Dùng script `generate_xcodeproj.rb` + CocoaPods (giống `SwiftBaseApp`)
```bash
cd ios/EducationApp
ruby generate_xcodeproj.rb
pod install
open EducationApp.xcworkspace
```
### Cách 2: Mở trực tiếp bằng XcodeGen (không cần CocoaPods)
```bash
cd ios/EducationApp
xcodegen generate
open EducationApp.xcodeproj
```
(Dự án có sẵn `#if canImport(ObjectMapper)` / `#if canImport(Kingfisher)` nên build xanh cả khi có hoặc không có `pod install`.)

## 3. Chuyển sang API thật
Mở `EducationApp/Config/AppConfig.swift`, đổi `BuildConfigEnum.dataSourceMode` từ `.mock` sang `.remote` và cập nhật `baseUrl`.

## 4. Lưu ý kiểm thử
Môi trường tạo mã là Linux container (không có macOS/Xcode), nên chưa chạy `xcodebuild` thực tế. Toàn bộ tệp `.xib` đã được kiểm tra tự động về cấu trúc XML, tính duy nhất của ID và khớp 1–1 với mọi `@IBOutlet`/`@IBAction` trong các file `.swift`.
