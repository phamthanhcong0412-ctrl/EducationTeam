import CoreGraphics
import Foundation

enum GradeBand: String, Codable {
    case early   // Grades 1–2
    case middle  // Grades 3–4
    case upper   // Grades 5–6

    static func from(gradeId: Int) -> GradeBand {
        switch gradeId {
        case 1, 2: return .early
        case 3, 4: return .middle
        default:   return .upper
        }
    }

    var primaryButtonHeight: CGFloat {
        self == .early ? 58 : 48
    }
}

enum UserRole: String, Codable {
    case guest
    case student
}

enum ContentVisibility: String, Codable {
    case `public` = "public"
    case groupOnly
}

enum PublicationStatus: String, Codable {
    case draft
    case published
    case archived
}

enum OutlineFormat: String, Codable {
    case structured
    case pdf
    case docx
    case none
}

enum ExerciseType: String, Codable {
    case multipleChoice
    case trueFalse
    case matching
}

enum LessonProgressState: String, Codable {
    case notStarted
    case inProgress
    case completed
}

enum NetworkSimulationMode: String, CaseIterable {
    case normal = "Bình thường"
    case slow = "Đang tải"
    case offline = "Mất mạng"
    case error = "Lỗi kết nối"
}

struct GradeLevel: Codable, Equatable {
    let id: Int
    let label: String
    let subtitle: String
}

struct Subject: Codable, Equatable {
    let id: String
    let name: String
    let shortName: String
    let gradeIds: [Int]
    let sfSymbol: String
    let accentHex: String
}

struct Teacher: Codable, Equatable {
    let id: String
    let name: String
    let title: String
    let avatarURL: String
    let bio: String
    let subjectIds: [String]
    let gradeIds: [Int]
    let isPrimary: Bool
}

struct Course: Codable, Equatable {
    let id: String
    let teacherId: String
    let title: String
    let description: String
    let coverURL: String?
    let gradeId: Int
    let subjectId: String
    let chapterIds: [String]
}

struct Chapter: Codable, Equatable {
    let id: String
    let courseId: String
    let title: String
    let order: Int
    let lessonIds: [String]
}

struct StructuredOutlineSection: Codable, Equatable {
    let heading: String
    let bullets: [String]
    let example: String?
}

struct Outline: Codable, Equatable {
    let id: String
    let title: String
    let format: OutlineFormat
    let structuredContent: [StructuredOutlineSection]?
    let fileURL: String?
    let fileSize: String?
    let allowDownload: Bool
}

struct Attachment: Codable, Equatable {
    let id: String
    let title: String
    let fileURL: String
    let mimeType: String
    let fileSize: String
    let allowDownload: Bool
    let isBrokenDemo: Bool

    var isPDF: Bool { mimeType == "application/pdf" }
}

struct Lesson: Codable, Equatable {
    let id: String
    let courseId: String
    let chapterId: String
    let teacherId: String
    let gradeId: Int
    let subjectId: String
    let title: String
    let summary: String
    let objectives: [String]
    let thumbnailURL: String?
    let youtubeVideoId: String?
    let youtubeUnavailableNote: String?
    let outlineId: String?
    let attachments: [Attachment]
    let exerciseSetId: String?
    let visibility: ContentVisibility
    let allowedGroupIds: [String]
    let publicationStatus: PublicationStatus
    let publishedAt: Date
    let order: Int
    let audioGuideText: String?
}

struct MatchingPair: Codable, Equatable {
    let id: String
    let left: String
    let right: String
}

struct Exercise: Codable, Equatable {
    let id: String
    let lessonId: String
    let type: ExerciseType
    let prompt: String
    let options: [String]
    let matchingPairs: [MatchingPair]
    let correctAnswer: String
    let explanation: String
    let hint: String
    let order: Int
    let topicTag: String
}

struct StudyGroup: Codable, Equatable {
    let id: String
    let inviteCode: String
    let teacherId: String
    let name: String
    let gradeId: Int
    let description: String
    let isExpired: Bool
}

struct LessonProgress: Codable, Equatable {
    let lessonId: String
    var videoPositionSeconds: Double
    var videoProgress: Double
    var isCompleted: Bool
    var updatedAt: Date
    var bestExerciseScore: Int?
    var totalExercises: Int?

    var state: LessonProgressState {
        if isCompleted { return .completed }
        if videoProgress > 0 || (bestExerciseScore ?? 0) > 0 { return .inProgress }
        return .notStarted
    }
}

struct StudentProfile: Codable, Equatable {
    var id: String
    var displayName: String
    var avatarId: String
    var gradeId: Int
    var favoriteSubjectIds: [String]
    var role: UserRole
    var accountEmail: String?
}

struct LessonFilter: Equatable {
    var query: String = ""
    var gradeId: Int? = nil
    var subjectId: String? = nil
    var teacherId: String? = nil
    var requireVideo: Bool = false
    var requireOutline: Bool = false
    var requireExercise: Bool = false
    var requirePDF: Bool = false

    var isDefault: Bool {
        query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && gradeId == nil
            && subjectId == nil
            && teacherId == nil
            && !requireVideo
            && !requireOutline
            && !requireExercise
            && !requirePDF
    }
}

/// Client-side access control mirroring backend authorization rules.
enum AccessControl {
    static func isAccessible(_ lesson: Lesson, joinedGroupIds: Set<String>) -> Bool {
        guard lesson.publicationStatus == .published else { return false }
        switch lesson.visibility {
        case .public:
            return true
        case .groupOnly:
            return !Set(lesson.allowedGroupIds).isDisjoint(with: joinedGroupIds)
        }
    }
}

/// Non-destructive Guest -> Student progress merger.
enum ProgressMerger {
    static func merge(
        guest: [String: LessonProgress],
        account: [String: LessonProgress]
    ) -> [String: LessonProgress] {
        var result = account
        for (lessonId, guestProgress) in guest {
            guard let existing = result[lessonId] else {
                result[lessonId] = guestProgress
                continue
            }
            let mergedScore: Int?
            if existing.bestExerciseScore != nil || guestProgress.bestExerciseScore != nil {
                mergedScore = max(existing.bestExerciseScore ?? 0, guestProgress.bestExerciseScore ?? 0)
            } else {
                mergedScore = nil
            }
            result[lessonId] = LessonProgress(
                lessonId: lessonId,
                videoPositionSeconds: max(existing.videoPositionSeconds, guestProgress.videoPositionSeconds),
                videoProgress: max(existing.videoProgress, guestProgress.videoProgress),
                isCompleted: existing.isCompleted || guestProgress.isCompleted,
                updatedAt: max(existing.updatedAt, guestProgress.updatedAt),
                bestExerciseScore: mergedScore,
                totalExercises: guestProgress.totalExercises ?? existing.totalExercises
            )
        }
        return result
    }
}

/// Pure, unit-testable exercise grading & 2-wrong-attempt hint session.
final class ExerciseGradingSession {
    let questions: [Exercise]
    private(set) var currentIndex: Int = 0
    var selectedOption: String? = nil
    var activeLeftId: String? = nil
    var matchedPairs: [String: String] = [:]
    private(set) var isCheckedCorrect: Bool? = nil
    private(set) var consecutiveWrongAttempts: Int = 0
    private(set) var firstTryCorrectCount: Int = 0
    private(set) var reviewTopics: [String] = []
    private(set) var isFinished: Bool = false

    init(questions: [Exercise]) {
        self.questions = questions
    }

    var currentQuestion: Exercise? {
        questions.itemAtIndex(index: currentIndex)
    }

    var shouldShowHint: Bool {
        consecutiveWrongAttempts >= 2
    }

    var canSubmit: Bool {
        guard let question = currentQuestion else { return false }
        if question.type == .matching {
            return matchedPairs.count == question.matchingPairs.count
        }
        return selectedOption != nil
    }

    func selectOption(_ option: String) {
        guard isCheckedCorrect != true else { return }
        selectedOption = option
        if isCheckedCorrect == false { isCheckedCorrect = nil }
    }

    func tapLeft(_ id: String) {
        guard isCheckedCorrect != true else { return }
        activeLeftId = (activeLeftId == id) ? nil : id
    }

    func tapRight(_ rightText: String) {
        guard isCheckedCorrect != true, let leftId = activeLeftId else { return }
        for (key, value) in matchedPairs where value == rightText {
            matchedPairs.removeValue(forKey: key)
        }
        matchedPairs[leftId] = rightText
        activeLeftId = nil
        if isCheckedCorrect == false { isCheckedCorrect = nil }
    }

    @discardableResult
    func checkAnswer() -> Bool {
        guard let question = currentQuestion, canSubmit else { return false }
        let isCorrect: Bool
        switch question.type {
        case .multipleChoice, .trueFalse:
            isCorrect = (selectedOption == question.correctAnswer)
        case .matching:
            isCorrect = question.matchingPairs.allSatisfy { matchedPairs[$0.id] == $0.right }
        }

        isCheckedCorrect = isCorrect
        if isCorrect {
            if consecutiveWrongAttempts == 0 {
                firstTryCorrectCount += 1
            }
        } else {
            consecutiveWrongAttempts += 1
            if !reviewTopics.contains(question.topicTag) {
                reviewTopics.append(question.topicTag)
            }
        }
        return isCorrect
    }

    func advance() {
        if currentIndex + 1 >= questions.count {
            isFinished = true
        } else {
            currentIndex += 1
            resetCurrent()
        }
    }

    func restart() {
        currentIndex = 0
        firstTryCorrectCount = 0
        reviewTopics = []
        isFinished = false
        resetCurrent()
    }

    private func resetCurrent() {
        selectedOption = nil
        activeLeftId = nil
        matchedPairs = [:]
        isCheckedCorrect = nil
        consecutiveWrongAttempts = 0
    }
}
