import Foundation

/// Quyền hiển thị bài học: công khai cho mọi học sinh hoặc giới hạn theo nhóm lớp.
enum ContentVisibility: String, Codable, Hashable {
    case isPublic = "public"
    case groupOnly = "groupOnly"
}

/// Trạng thái xuất bản bài giảng (chỉ bài `published` mới hiển thị cho học sinh).
enum PublicationStatus: String, Codable, Hashable {
    case draft
    case published
    case archived
}

/// Định dạng đề cương gắn kèm bài học.
enum OutlineFormat: String, Codable, Hashable {
    case structured
    case pdf
    case none
}

/// Trạng thái video YouTube gắn kèm bài học (không tự tạo `videoId` giả).
enum YouTubeVideoStatus: String, Codable, Hashable {
    case embeddable
    case unavailable
    case notLinked = "not_linked"
    case none
}

/// Trạng thái học tập của học sinh trên một bài học.
enum LessonStatus: String, Codable, Hashable {
    case notStarted = "not_started"
    case inProgress = "in_progress"
    case completed
}

/// Ba mục nội dung bên trong màn Chi tiết bài học (`LessonDetailView`).
enum LessonTab: String, CaseIterable, Identifiable {
    case content
    case outline
    case practice

    var id: String { rawValue }

    /// Nhãn hiển thị tiếng Việt ngắn gọn.
    var title: String {
        switch self {
        case .content: return "Nội dung"
        case .outline: return "Đề cương"
        case .practice: return "Luyện tập"
        }
    }
}
