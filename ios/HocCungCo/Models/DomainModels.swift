import Foundation

// MARK: - Strict Domain Enums (No arbitrary status strings)

public enum GradeBand: String, Codable, Sendable {
    case early  // Lớp 1–2
    case middle // Lớp 3–4
    case upper  // Lớp 5–6

    public static func from(gradeId: Int) -> GradeBand {
        switch gradeId {
        case ...2: return .early
        case 3...4: return .middle
        default: return .upper
        }
    }
}

public enum ContentVisibility: String, Codable, Sendable {
    case `public`
    case groupOnly
}

public enum PublicationStatus: String, Codable, Sendable {
    case draft
    case published
    case archived
}

public enum OutlineFormat: String, Codable, Sendable {
    case structured
    case pdf
    case docx
    case none
}

public enum ExerciseType: String, Codable, Sendable {
    case multipleChoice
    case trueFalse
    case matching
}

public enum UserRole: String, Codable, Sendable {
    case guest
    case student
    case teacher
    case parent
}

public enum LessonCompletionState: Equatable, Sendable {
    case notStarted
    case inProgress
    case completed
}

// MARK: - Core Codable & Identifiable Entities

public struct GradeLevel: Codable, Identifiable, Hashable, Sendable {
    public let id: Int
    public let label: String
    public let subtitle: String
    public var band: GradeBand { GradeBand.from(gradeId: id) }
}

public struct Subject: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let shortName: String
    public let gradeIds: [Int]
    public let sfSymbol: String
    public let accentHex: String
}

public struct Teacher: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let title: String
    public let avatarURL: String
    public let bio: String
    public let subjectIds: [String]
    public let gradeIds: [Int]
    public let isPrimary: Bool
}

public struct Course: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let teacherId: String
    public let title: String
    public let description: String
    public let coverURL: String?
    public let gradeId: Int
    public let subjectId: String
    public let chapterIds: [String]
}

public struct Chapter: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let courseId: String
    public let title: String
    public let order: Int
    public let lessonIds: [String]
}

public struct Attachment: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let fileURL: String
    public let mimeType: String
    public let fileSize: String
    public let allowDownload: Bool
    public let isBrokenDemo: Bool

    public var isPDF: Bool { mimeType == "application/pdf" }
}

public struct StructuredOutlineSection: Codable, Hashable, Sendable {
    public let heading: String
    public let bullets: [String]
    public let example: String?
}

public struct Outline: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let format: OutlineFormat
    public let structuredContent: [StructuredOutlineSection]?
    public let fileURL: String?
    public let fileSize: String?
    public let allowDownload: Bool
}

public struct MatchingPair: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let left: String
    public let right: String
}

public struct Exercise: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let lessonId: String
    public let type: ExerciseType
    public let prompt: String
    public let options: [String]
    public let matchingPairs: [MatchingPair]
    public let correctAnswer: String
    public let explanation: String
    public let hint: String
    public let order: Int
    public let topicTag: String
}

public struct Lesson: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let courseId: String
    public let chapterId: String
    public let teacherId: String
    public let gradeId: Int
    public let subjectId: String
    public let title: String
    public let summary: String
    public let objectives: [String]
    public let thumbnailURL: String?
    public let youtubeVideoId: String?
    public let youtubeUnavailableNote: String?
    public let outlineId: String?
    public let attachments: [Attachment]
    public let exerciseSetId: String?
    public let visibility: ContentVisibility
    public let allowedGroupIds: [String]
    public let publicationStatus: PublicationStatus
    public let publishedAt: Date
    public let order: Int
    public let audioGuideText: String?
}

public struct LessonProgress: Codable, Identifiable, Hashable, Sendable {
    public var id: String { lessonId }
    public let lessonId: String
    public var videoPositionSeconds: Double
    public var videoProgress: Double // 0.0...1.0 — strictly decoupled from isCompleted
    public var isCompleted: Bool
    public var updatedAt: Date
    public var bestExerciseScore: Int?
    public var totalExercises: Int?

    public var state: LessonCompletionState {
        if isCompleted { return .completed }
        if videoProgress > 0 || (bestExerciseScore ?? 0) > 0 { return .inProgress }
        return .notStarted
    }
}

public struct StudentProfile: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public var displayName: String
    public var avatarId: String
    public var gradeId: Int
    public var favoriteSubjectIds: [String]
    public var role: UserRole
    public var accountEmail: String?
}

public struct StudyGroup: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let inviteCode: String
    public let teacherId: String
    public let name: String
    public let gradeId: Int
    public let description: String
    public let isExpired: Bool
}

public struct PaginatedResponse<T: Codable & Sendable>: Codable, Sendable {
    public let items: [T]
    public let page: Int
    public let pageSize: Int
    public let hasMore: Bool
}
