import Foundation

/// Khối lớp học (Lớp 1 đến Lớp 6).
struct Grade: Identifiable, Codable, Hashable {
    let id: Int
    let label: String
}

/// Môn học hiển thị trên lưới pastel ở Trang chủ.
struct Subject: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let shortName: String
    let gradeIds: [Int]
}

/// Thông tin giáo viên phụ trách bộ bài giảng.
struct Teacher: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let bio: String
    let subjectIds: [String]
    let gradeIds: [Int]
}

/// Bộ bài giảng theo quan hệ: Giáo viên → Bộ bài → Chương → Bài học.
struct Course: Identifiable, Codable, Hashable {
    let id: String
    let teacherId: String
    let subjectId: String
    let gradeId: Int
    let title: String
    let description: String
}

/// Chương học nằm trong một bộ bài giảng.
struct Chapter: Identifiable, Codable, Hashable {
    let id: String
    let courseId: String
    let order: Int
    let title: String
}

/// Nội dung từng trang tài liệu PDF minh họa (dùng để tạo PDF thật bằng Core Graphics/PDFKit).
struct PDFPageContent: Codable, Hashable {
    let pageNumber: Int
    let heading: String
    let paragraphs: [String]
    let callout: String?
}

/// Tệp đính kèm của bài học.
struct Attachment: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let mimeType: String
    let fileSize: String
    let allowDownload: Bool
    let pages: [PDFPageContent]
}

/// Một mục lớn trong đề cương có cấu trúc.
struct OutlineSection: Identifiable, Codable, Hashable {
    var id: String { heading }
    let heading: String
    let bullets: [String]
    let example: String?
}

/// Đề cương bài học (dạng cấu trúc native hoặc file PDF).
struct Outline: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let format: OutlineFormat
    let sections: [OutlineSection]
    let pdfPages: [PDFPageContent]
    let fileSize: String?
    let allowDownload: Bool
}

/// Câu hỏi trắc nghiệm 4 lựa chọn hiển thị ngay trong mục Luyện tập.
struct Exercise: Identifiable, Codable, Hashable {
    let id: String
    let question: String
    let options: [String]
    let correctIndex: Int
    let explanation: String
}

/// Chi tiết một bài học.
struct Lesson: Identifiable, Codable, Hashable {
    let id: String
    let courseId: String
    let chapterId: String
    let teacherId: String
    let gradeId: Int
    let subjectId: String
    let order: Int
    let title: String
    let summary: String
    let detailParagraph: String?
    let keyTakeaway: String?
    let durationLabel: String
    let youtubeVideoId: String?
    let youtubeStatus: YouTubeVideoStatus
    let youtubeNote: String?
    let outlineId: String?
    let attachments: [Attachment]
    let exercises: [Exercise]
    let visibility: ContentVisibility
    let publicationStatus: PublicationStatus
    let allowedGroupIds: [String]
}

/// Tiến độ học tập của học sinh cho từng bài học.
/// Lưu ý: `videoProgress` được tách riêng khỏi `isCompleted`.
struct LessonProgress: Codable, Hashable {
    let lessonId: String
    var videoProgress: Double
    /// Chỉ chuyển thành `true` khi học sinh chủ động bấm "Đánh dấu đã học".
    var isCompleted: Bool
    var updatedAt: Date
}

/// Hồ sơ học sinh tối giản lưu cục bộ trên máy.
struct StudentProfile: Codable, Hashable {
    var displayName: String
    var gradeId: Int
}

/// Toàn bộ danh mục bài giảng (nguồn dữ liệu mẫu hoặc tải từ API).
struct LearningCatalog: Codable, Hashable {
    let grades: [Grade]
    let subjects: [Subject]
    let teachers: [Teacher]
    let courses: [Course]
    let chapters: [Chapter]
    let outlines: [String: Outline]
    let lessons: [Lesson]
}
