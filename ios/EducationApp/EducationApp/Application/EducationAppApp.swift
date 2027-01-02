import SwiftUI

/// Điểm vào chính (Entry Point) của ứng dụng iOS "Học cùng cô".
/// Thiết kế theo kiến trúc SwiftUI thuần (iOS 16+) gồm đúng 3 màn hình:
/// 1. Trang chủ (`HomeView`)
/// 2. Bộ bài giảng (`CourseDetailView`)
/// 3. Chi tiết bài học (`LessonDetailView`)
@main
struct EducationAppApp: App {
    /// Kho trạng thái toàn cục lưu tiến độ học, bài đã lưu và khối lớp hiện tại.
    @StateObject private var store = LearningStore()

    /// Ngăn xếp điều hướng gốc cho `NavigationStack` (hỗ trợ vuốt cạnh để quay lại).
    @State private var navigationPath: [AppRoute] = []

    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $navigationPath) {
                HomeView(
                    onOpenCourse: { courseId in
                        navigationPath.append(.course(courseId))
                    },
                    onOpenLesson: { lessonId in
                        navigationPath.append(.lesson(lessonId))
                    }
                )
                .navigationDestination(for: AppRoute.self) { route in
                    switch route {
                    case .course(let courseId):
                        CourseDetailView(
                            courseId: courseId,
                            onBack: { popTop() },
                            onOpenLesson: { lessonId in
                                navigationPath.append(.lesson(lessonId))
                            }
                        )
                    case .lesson(let lessonId):
                        LessonDetailView(
                            lessonId: lessonId,
                            onBack: { popTop() },
                            onNavigateLesson: { targetLessonId in
                                replaceTopLesson(with: targetLessonId)
                            }
                        )
                    }
                }
            }
            .environmentObject(store)
            .tint(AppTheme.textPrimary)
        }
    }

    /// Quay lại màn trước đó nếu ngăn xếp còn phần tử.
    private func popTop() {
        guard !navigationPath.isEmpty else { return }
        navigationPath.removeLast()
    }

    /// Thay thế màn bài học hiện tại khi bấm "Bài trước" hoặc "Bài tiếp theo"
    /// để tránh chất chồng quá nhiều màn hình giống nhau trong ngăn xếp.
    private func replaceTopLesson(with lessonId: String) {
        if let last = navigationPath.last, case .lesson = last {
            navigationPath[navigationPath.count - 1] = .lesson(lessonId)
        } else {
            navigationPath.append(.lesson(lessonId))
        }
    }
}

/// Các tuyến điều hướng của ứng dụng (chỉ gồm màn 2 và màn 3; màn 1 là gốc).
enum AppRoute: Hashable {
    case course(String)
    case lesson(String)
}
