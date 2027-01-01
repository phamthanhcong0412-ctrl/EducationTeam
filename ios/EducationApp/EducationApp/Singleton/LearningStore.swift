import Foundation

/// Persisted student learning state singleton (saved via CacheUtils / UserDefaults JSON).
final class LearningStore {
    static let shared = LearningStore()

    private struct Snapshot: Codable {
        var hasCompletedOnboarding: Bool
        var profile: StudentProfile
        var savedLessonIds: [String]
        var followedTeacherIds: [String]
        var joinedGroupIds: [String]
        var downloadedDocumentIds: [String]
        var progressMap: [String: LessonProgress]
        var soundEnabled: Bool
        var preferredColorSchemeRaw: String
    }

    private let storageKey = "education_app_snapshot_v1"

    private(set) var hasCompletedOnboarding: Bool = false
    private(set) var profile: StudentProfile = StudentProfile(
        id: "guest-local",
        displayName: "Minh An",
        avatarId: "owl",
        gradeId: 3,
        favoriteSubjectIds: ["math", "vietnamese"],
        role: .guest,
        accountEmail: nil
    )
    private(set) var savedLessonIds: [String] = ["lesson-g3-math-1"]
    private(set) var followedTeacherIds: Set<String> = ["teacher-primary"]
    private(set) var joinedGroupIds: Set<String> = []
    private(set) var downloadedDocumentIds: Set<String> = []
    private(set) var progressMap: [String: LessonProgress] = [:]
    private(set) var soundEnabled: Bool = true
    private(set) var preferredColorSchemeRaw: String = "system"
    var simulationMode: NetworkSimulationMode = .normal {
        didSet { notifyChange() }
    }

    var gradeBand: GradeBand { GradeBand.from(gradeId: profile.gradeId) }

    private init() {
        load()
    }

    func completeOnboarding(gradeId: Int, displayName: String, avatarId: String, favoriteSubjectIds: [String]) {
        profile.gradeId = gradeId
        let trimmed = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        profile.displayName = trimmed.isEmpty ? "Bạn nhỏ" : trimmed
        profile.avatarId = avatarId
        profile.favoriteSubjectIds = favoriteSubjectIds
        hasCompletedOnboarding = true
        save()
        NotificationCenter.default.post(name: .learningOnboardingDidComplete, object: nil)
    }

    func setGrade(_ gradeId: Int) {
        profile.gradeId = gradeId
        save()
    }

    func setSoundEnabled(_ enabled: Bool) {
        soundEnabled = enabled
        save()
    }

    func setPreferredColorSchemeRaw(_ raw: String) {
        preferredColorSchemeRaw = raw
        save()
        NotificationCenter.default.post(name: .learningThemeDidChange, object: nil)
    }

    func toggleSave(lessonId: String) {
        if let index = savedLessonIds.firstIndex(of: lessonId) {
            savedLessonIds.remove(at: index)
        } else {
            savedLessonIds.insert(lessonId, at: 0)
        }
        save()
    }

    func toggleFollow(teacherId: String) {
        if followedTeacherIds.contains(teacherId) {
            followedTeacherIds.remove(teacherId)
        } else {
            followedTeacherIds.insert(teacherId)
        }
        save()
    }

    func joinGroup(_ groupId: String) {
        joinedGroupIds.insert(groupId)
        save()
    }

    func markDownloaded(documentId: String) {
        downloadedDocumentIds.insert(documentId)
        save()
    }

    func markLessonInProgress(lessonId: String, progress: Double = 0.35) {
        var current = progressMap[lessonId] ?? LessonProgress(
            lessonId: lessonId,
            videoPositionSeconds: 0,
            videoProgress: 0,
            isCompleted: false,
            updatedAt: Date()
        )
        current.videoProgress = max(current.videoProgress, progress)
        current.updatedAt = Date()
        progressMap[lessonId] = current
        save()
    }

    func toggleLessonCompleted(lessonId: String, explicit: Bool? = nil) {
        var current = progressMap[lessonId] ?? LessonProgress(
            lessonId: lessonId,
            videoPositionSeconds: 0,
            videoProgress: 0,
            isCompleted: false,
            updatedAt: Date()
        )
        current.isCompleted = explicit ?? !current.isCompleted
        current.updatedAt = Date()
        progressMap[lessonId] = current
        save()
    }

    func recordExerciseScore(lessonId: String, score: Int, total: Int) {
        var current = progressMap[lessonId] ?? LessonProgress(
            lessonId: lessonId,
            videoPositionSeconds: 0,
            videoProgress: 0,
            isCompleted: false,
            updatedAt: Date()
        )
        current.bestExerciseScore = max(score, current.bestExerciseScore ?? 0)
        current.totalExercises = total
        current.updatedAt = Date()
        progressMap[lessonId] = current
        save()
    }

    @discardableResult
    func signInDemoStudent(email: String) -> Int {
        let simulatedCloud: [String: LessonProgress] = [
            "lesson-g3-math-2": LessonProgress(
                lessonId: "lesson-g3-math-2",
                videoPositionSeconds: 180,
                videoProgress: 0.45,
                isCompleted: false,
                updatedAt: Date()
            )
        ]
        let merged = ProgressMerger.merge(guest: progressMap, account: simulatedCloud)
        progressMap = merged
        profile.role = .student
        profile.accountEmail = email
        AppUser.shared.userName = email
        save()
        return merged.count
    }

    func signOutToGuest() {
        profile.role = .guest
        profile.accountEmail = nil
        AppUser.shared.logout()
        save()
    }

    var firstInProgressLesson: Lesson? {
        let inProgressIds = progressMap.values
            .filter { $0.state == .inProgress }
            .sorted { $0.updatedAt > $1.updatedAt }
            .map(\.lessonId)
        for lessonId in inProgressIds {
            if let lesson = MockCatalog.lessons.first(where: {
                $0.id == lessonId && AccessControl.isAccessible($0, joinedGroupIds: joinedGroupIds)
            }) {
                return lesson
            }
        }
        return nil
    }

    private func load() {
        guard let data = CacheUtils.shared.data(forKey: storageKey),
              let snapshot = try? JSONDecoder().decode(Snapshot.self, from: data) else {
            return
        }
        hasCompletedOnboarding = snapshot.hasCompletedOnboarding
        profile = snapshot.profile
        savedLessonIds = snapshot.savedLessonIds
        followedTeacherIds = Set(snapshot.followedTeacherIds)
        joinedGroupIds = Set(snapshot.joinedGroupIds)
        downloadedDocumentIds = Set(snapshot.downloadedDocumentIds)
        progressMap = snapshot.progressMap
        soundEnabled = snapshot.soundEnabled
        preferredColorSchemeRaw = snapshot.preferredColorSchemeRaw
    }

    private func save() {
        let snapshot = Snapshot(
            hasCompletedOnboarding: hasCompletedOnboarding,
            profile: profile,
            savedLessonIds: savedLessonIds,
            followedTeacherIds: Array(followedTeacherIds),
            joinedGroupIds: Array(joinedGroupIds),
            downloadedDocumentIds: Array(downloadedDocumentIds),
            progressMap: progressMap,
            soundEnabled: soundEnabled,
            preferredColorSchemeRaw: preferredColorSchemeRaw
        )
        if let encoded = try? JSONEncoder().encode(snapshot) {
            CacheUtils.shared.set(encoded, forKey: storageKey)
        }
        notifyChange()
    }

    private func notifyChange() {
        NotificationCenter.default.post(name: .learningStoreDidChange, object: nil)
    }
}
