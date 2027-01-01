import Foundation
import SwiftData

/// SwiftData local persistence models restoring student profile, saved lessons,
/// lesson progress, followed teachers, joined study groups, and offline documents across app launches.
@Model
public final class PersistedStudentState {
    @Attribute(.unique) public var key: String
    public var hasCompletedOnboarding: Bool
    public var displayName: String
    public var avatarId: String
    public var gradeId: Int
    public var favoriteSubjectIds: [String]
    public var roleRaw: String
    public var accountEmail: String?
    public var savedLessonIds: [String]
    public var followedTeacherIds: [String]
    public var joinedGroupIds: [String]
    public var downloadedDocumentIds: [String]
    public var soundEnabled: Bool
    public var preferredColorSchemeRaw: String // system, light, dark

    public init(key: String = "singleton") {
        self.key = key
        self.hasCompletedOnboarding = false
        self.displayName = "Minh An"
        self.avatarId = "owl"
        self.gradeId = 3
        self.favoriteSubjectIds = ["toan", "tieng-viet"]
        self.roleRaw = UserRole.guest.rawValue
        self.accountEmail = nil
        self.savedLessonIds = ["l3-toan-1"]
        self.followedTeacherIds = ["teacher-lan"]
        self.joinedGroupIds = []
        self.downloadedDocumentIds = []
        self.soundEnabled = true
        self.preferredColorSchemeRaw = "system"
    }
}

@Model
public final class PersistedLessonProgress {
    @Attribute(.unique) public var lessonId: String
    public var videoPositionSeconds: Double
    public var videoProgress: Double
    public var isCompleted: Bool
    public var updatedAt: Date
    public var bestExerciseScore: Int?
    public var totalExercises: Int?

    public init(from progress: LessonProgress) {
        self.lessonId = progress.lessonId
        self.videoPositionSeconds = progress.videoPositionSeconds
        self.videoProgress = progress.videoProgress
        self.isCompleted = progress.isCompleted
        self.updatedAt = progress.updatedAt
        self.bestExerciseScore = progress.bestExerciseScore
        self.totalExercises = progress.totalExercises
    }

    public func toDomain() -> LessonProgress {
        LessonProgress(
            lessonId: lessonId,
            videoPositionSeconds: videoPositionSeconds,
            videoProgress: videoProgress,
            isCompleted: isCompleted,
            updatedAt: updatedAt,
            bestExerciseScore: bestExerciseScore,
            totalExercises: totalExercises
        )
    }
}
