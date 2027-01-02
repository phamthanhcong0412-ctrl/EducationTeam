import Combine
import Foundation

/// Cấu trúc lưu trữ bền vững trong `UserDefaults`.
private struct PersistedLearningState: Codable {
    var profile: StudentProfile
    var progressMap: [String: LessonProgress]
    var savedLessonIds: [String]
    var downloadedAttachmentIds: [String]
}

/// Kho trạng thái trung tâm của ứng dụng "Học cùng cô".
/// Quản lý hồ sơ lớp học, tiến độ học từng bài, bài đã lưu và tệp đã tải.
@MainActor
final class LearningStore: ObservableObject {
    @Published private(set) var catalog: LearningCatalog
    @Published private(set) var profile: StudentProfile
    @Published private(set) var progressMap: [String: LessonProgress]
    @Published private(set) var savedLessonIds: Set<String>
    @Published private(set) var downloadedAttachmentIds: Set<String>

    private let defaults: UserDefaults
    private let storageKey: String

    /// Khởi tạo với dữ liệu mẫu đồng bộ và khôi phục trạng thái đã lưu từ `UserDefaults`.
    /// Có thể truyền `UserDefaults` riêng khi chạy Unit Test.
    init(
        catalog: LearningCatalog = MockLearningRepository.makeSampleCatalog(),
        defaults: UserDefaults = .standard,
        storageKey: String = "hoc_cung_co_stitch_v2"
    ) {
        self.catalog = catalog
        self.defaults = defaults
        self.storageKey = storageKey

        if let data = defaults.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode(PersistedLearningState.self, from: data) {
            self.profile = decoded.profile
            self.progressMap = decoded.progressMap
            self.savedLessonIds = Set(decoded.savedLessonIds)
            self.downloadedAttachmentIds = Set(decoded.downloadedAttachmentIds)
        } else {
            // Trạng thái mặc định lần đầu mở app: khớp giao diện Stitch (Gia Bảo, Lớp 4, Toán 2/5 bài)
            self.profile = StudentProfile(displayName: "Gia Bảo", gradeId: 4)
            let now = Date()
            self.progressMap = [
                "les-m4-1": LessonProgress(
                    lessonId: "les-m4-1",
                    videoProgress: 1.0,
                    isCompleted: true,
                    updatedAt: now.addingTimeInterval(-3600 * 5)
                ),
                "les-m4-2": LessonProgress(
                    lessonId: "les-m4-2",
                    videoProgress: 1.0,
                    isCompleted: true,
                    updatedAt: now.addingTimeInterval(-3600 * 3)
                ),
                "les-m4-3": LessonProgress(
                    lessonId: "les-m4-3",
                    videoProgress: 0.35,
                    isCompleted: false,
                    updatedAt: now.addingTimeInterval(-120)
                )
            ]
            self.savedLessonIds = ["les-m4-3"]
            self.downloadedAttachmentIds = []
        }
    }

    // MARK: - Hành động người dùng

    /// Đổi khối lớp hiển thị trên Trang chủ.
    /// Cam kết: không bao giờ xóa tiến độ học hay danh sách bài đã lưu.
    func setGrade(_ gradeId: Int) {
        guard (1...6).contains(gradeId), profile.gradeId != gradeId else { return }
        profile.gradeId = gradeId
        persist()
    }

    /// Ghi nhận học sinh mở bài học (chuyển từ `not_started` sang `in_progress`, không tự đánh dấu hoàn thành).
    func markOpened(_ lessonId: String) {
        if progressMap[lessonId] == nil {
            progressMap[lessonId] = LessonProgress(
                lessonId: lessonId,
                videoProgress: 0,
                isCompleted: false,
                updatedAt: Date()
            )
            persist()
        }
    }

    /// Cập nhật tiến độ xem video (0.0...1.0), tách riêng khỏi trạng thái đã hoàn thành.
    func recordVideoProgress(_ lessonId: String, ratio: Double) {
        let clamped = max(0, min(1, ratio))
        let existing = progressMap[lessonId]
        progressMap[lessonId] = LessonProgress(
            lessonId: lessonId,
            videoProgress: max(existing?.videoProgress ?? 0, clamped),
            isCompleted: existing?.isCompleted ?? false,
            updatedAt: Date()
        )
        persist()
    }

    /// Chỉ đổi trạng thái hoàn thành khi học sinh chủ động chạm nút "Đánh dấu đã học".
    func toggleCompleted(_ lessonId: String) {
        let existing = progressMap[lessonId]
        let nextCompleted = !(existing?.isCompleted ?? false)
        progressMap[lessonId] = LessonProgress(
            lessonId: lessonId,
            videoProgress: existing?.videoProgress ?? 0,
            isCompleted: nextCompleted,
            updatedAt: Date()
        )
        persist()
    }

    /// Lưu hoặc bỏ lưu một bài học.
    func toggleSaved(_ lessonId: String) {
        if savedLessonIds.contains(lessonId) {
            savedLessonIds.remove(lessonId)
        } else {
            savedLessonIds.insert(lessonId)
        }
        persist()
    }

    /// Đánh dấu tệp PDF đã được tạo / lưu cục bộ trên máy.
    func markAttachmentDownloaded(_ attachmentId: String) {
        downloadedAttachmentIds.insert(attachmentId)
        persist()
    }

    // MARK: - Truy vấn tiện lợi cho 3 màn hình

    func subject(for id: String) -> Subject? {
        catalog.subjects.first { $0.id == id }
    }

    func teacher(for id: String) -> Teacher? {
        catalog.teachers.first { $0.id == id }
    }

    func course(for id: String) -> Course? {
        catalog.courses.first { $0.id == id }
    }

    func lesson(for id: String) -> Lesson? {
        catalog.lessons.first { $0.id == id }
    }

    func outline(for id: String?) -> Outline? {
        guard let id else { return nil }
        return catalog.outlines[id]
    }

    func accessibleLessons(in courseId: String) -> [Lesson] {
        catalog.lessons
            .filter { $0.courseId == courseId && AccessControl.isAccessible($0) }
            .sorted { $0.order < $1.order }
    }

    func accessibleLessons(for gradeId: Int) -> [Lesson] {
        catalog.lessons
            .filter { $0.gradeId == gradeId && AccessControl.isAccessible($0) }
            .sorted { $0.order < $1.order }
    }

    func lessonStatus(for lessonId: String) -> LessonStatus {
        ProgressHelper.status(for: progressMap[lessonId])
    }

    // MARK: - Lưu trữ nội bộ

    private func persist() {
        let snapshot = PersistedLearningState(
            profile: profile,
            progressMap: progressMap,
            savedLessonIds: Array(savedLessonIds),
            downloadedAttachmentIds: Array(downloadedAttachmentIds)
        )
        if let encoded = try? JSONEncoder().encode(snapshot) {
            defaults.set(encoded, forKey: storageKey)
        }
    }
}
