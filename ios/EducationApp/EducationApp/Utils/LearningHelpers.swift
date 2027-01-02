import Foundation

/// Các hàm tiện ích thuần (pure functions) dễ viết Unit Test.
enum LearningHelpers {
    /// Lấy 2 chữ cái đầu từ tên tiếng Việt để hiển thị trong avatar tròn (ví dụ: "Cô Minh Anh" → "MA", "Gia Bảo" → "GB").
    static func initials(from name: String) -> String {
        let ignoredPrefixes: Set<String> = ["cô", "thầy", "bạn"]
        let words = name
            .split(separator: " ")
            .map(String.init)
            .filter { !ignoredPrefixes.contains($0.lowercased()) }

        let source = words.isEmpty ? name.split(separator: " ").map(String.init) : words
        let tail = source.suffix(2)
        let letters = tail.compactMap { $0.first }.map { String($0).uppercased() }.joined()
        return letters.isEmpty ? "HC" : letters
    }

    /// Định dạng số thứ tự bài học thành 2 chữ số (ví dụ: `1` → `"01"`).
    static func paddedNumber(_ value: Int) -> String {
        String(format: "%02d", max(0, value))
    }
}

/// Kiểm tra quyền truy cập bài học (chặn bài nháp/lưu trữ và bài chỉ dành riêng cho nhóm chưa tham gia).
enum AccessControl {
    static func isAccessible(_ lesson: Lesson, joinedGroupIds: Set<String> = []) -> Bool {
        guard lesson.publicationStatus == .published else { return false }
        if lesson.visibility == .isPublic { return true }
        return lesson.allowedGroupIds.contains { joinedGroupIds.contains($0) }
    }
}

/// Suy ra trạng thái học tập từ dữ liệu tiến độ của bài học.
enum ProgressHelper {
    static func status(for progress: LessonProgress?) -> LessonStatus {
        guard let progress else { return .notStarted }
        return progress.isCompleted ? .completed : .inProgress
    }
}
