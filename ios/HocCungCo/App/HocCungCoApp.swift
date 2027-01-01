import SwiftData
import SwiftUI

@MainActor
public final class AppStore: ObservableObject {
    public let config: AppConfig
    public let repository: LearningRepository
    public let mockRepo: MockRepository?
    public let speechGuide = SpeechGuideService()
    private let modelContext: ModelContext

    @Published public var hasCompletedOnboarding: Bool = false
    @Published public var profile: StudentProfile = StudentProfile(
        id: "guest-local",
        displayName: "Minh An",
        avatarId: "owl",
        gradeId: 3,
        favoriteSubjectIds: ["toan", "tieng-viet"],
        role: .guest,
        accountEmail: nil
    )
    @Published public var savedLessonIds: [String] = ["l3-toan-1"]
    @Published public var followedTeacherIds: Set<String> = ["teacher-lan"]
    @Published public var joinedGroupIds: Set<String> = []
    @Published public var downloadedDocumentIds: Set<String> = []
    @Published public var progressMap: [String: LessonProgress] = [:]
    @Published public var soundEnabled: Bool = true
    @Published public var preferredColorSchemeRaw: String = "system"
    @Published public var simulationMode: NetworkSimulationMode = .normal {
        didSet { mockRepo?.simulationMode = simulationMode }
    }

    public init(config: AppConfig = .demo, modelContext: ModelContext) {
        self.config = config
        self.modelContext = modelContext
        if config.dataSourceMode == .mock {
            let mock = MockRepository()
            self.mockRepo = mock
            self.repository = mock
        } else {
            self.mockRepo = nil
            self.repository = RemoteRepository(config: config)
        }
        loadFromSwiftData()
    }

    public var gradeBand: GradeBand { GradeBand.from(gradeId: profile.gradeId) }

    public var preferredColorScheme: ColorScheme? {
        switch preferredColorSchemeRaw {
        case "light": return .light
        case "dark": return .dark
        default: return nil
        }
    }

    private func loadFromSwiftData() {
        let stateDescriptor = FetchDescriptor<PersistedStudentState>()
        if let stored = try? modelContext.fetch(stateDescriptor).first {
            hasCompletedOnboarding = stored.hasCompletedOnboarding
            profile = StudentProfile(
                id: stored.roleRaw == UserRole.student.rawValue ? "student-demo-01" : "guest-local",
                displayName: stored.displayName,
                avatarId: stored.avatarId,
                gradeId: stored.gradeId,
                favoriteSubjectIds: stored.favoriteSubjectIds,
                role: UserRole(rawValue: stored.roleRaw) ?? .guest,
                accountEmail: stored.accountEmail
            )
            savedLessonIds = stored.savedLessonIds
            followedTeacherIds = Set(stored.followedTeacherIds)
            joinedGroupIds = Set(stored.joinedGroupIds)
            downloadedDocumentIds = Set(stored.downloadedDocumentIds)
            soundEnabled = stored.soundEnabled
            preferredColorSchemeRaw = stored.preferredColorSchemeRaw
        }

        let progDescriptor = FetchDescriptor<PersistedLessonProgress>()
        if let storedProgress = try? modelContext.fetch(progDescriptor) {
            progressMap = Dictionary(uniqueKeysWithValues: storedProgress.map { ($0.lessonId, $0.toDomain()) })
        }
    }

    private func persistState() {
        let descriptor = FetchDescriptor<PersistedStudentState>()
        let record = (try? modelContext.fetch(descriptor).first) ?? {
            let created = PersistedStudentState()
            modelContext.insert(created)
            return created
        }()
        record.hasCompletedOnboarding = hasCompletedOnboarding
        record.displayName = profile.displayName
        record.avatarId = profile.avatarId
        record.gradeId = profile.gradeId
        record.favoriteSubjectIds = profile.favoriteSubjectIds
        record.roleRaw = profile.role.rawValue
        record.accountEmail = profile.accountEmail
        record.savedLessonIds = savedLessonIds
        record.followedTeacherIds = Array(followedTeacherIds)
        record.joinedGroupIds = Array(joinedGroupIds)
        record.downloadedDocumentIds = Array(downloadedDocumentIds)
        record.soundEnabled = soundEnabled
        record.preferredColorSchemeRaw = preferredColorSchemeRaw
        try? modelContext.save()
    }

    private func persistProgress(_ progress: LessonProgress) {
        let targetId = progress.lessonId
        let descriptor = FetchDescriptor<PersistedLessonProgress>(predicate: #Predicate { $0.lessonId == targetId })
        if let existing = try? modelContext.fetch(descriptor).first {
            existing.videoPositionSeconds = progress.videoPositionSeconds
            existing.videoProgress = progress.videoProgress
            existing.isCompleted = progress.isCompleted
            existing.updatedAt = progress.updatedAt
            existing.bestExerciseScore = progress.bestExerciseScore
            existing.totalExercises = progress.totalExercises
        } else {
            modelContext.insert(PersistedLessonProgress(from: progress))
        }
        try? modelContext.save()
    }

    // MARK: - Domain Mutations

    public func completeOnboarding(gradeId: Int, displayName: String, avatarId: String, favorites: [String]) {
        profile.gradeId = gradeId
        profile.displayName = displayName.isEmpty ? "Bạn nhỏ" : displayName
        profile.avatarId = avatarId
        profile.favoriteSubjectIds = favorites
        hasCompletedOnboarding = true
        persistState()
    }

    public func setGrade(_ gradeId: Int) {
        // Switching grade never removes saved lessons or history
        profile.gradeId = gradeId
        persistState()
    }

    public func toggleSave(lessonId: String) {
        if let idx = savedLessonIds.firstIndex(of: lessonId) {
            savedLessonIds.remove(at: idx)
        } else {
            savedLessonIds.insert(lessonId, at: 0)
        }
        persistState()
    }

    public func toggleFollow(teacherId: String) {
        if followedTeacherIds.contains(teacherId) {
            followedTeacherIds.remove(teacherId)
        } else {
            followedTeacherIds.insert(teacherId)
        }
        persistState()
    }

    public func joinGroup(_ groupId: String) {
        joinedGroupIds.insert(groupId)
        persistState()
    }

    public func markDownloaded(documentId: String) {
        downloadedDocumentIds.insert(documentId)
        persistState()
    }

    public func toggleLessonCompleted(lessonId: String, explicit: Bool? = nil) {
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
        persistProgress(current)
    }

    public func recordExerciseScore(lessonId: String, score: Int, total: Int) {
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
        persistProgress(current)
    }

    public func signInDemoStudent(email: String) -> Int {
        let simulatedCloud: [String: LessonProgress] = [
            "l3-toan-2": LessonProgress(lessonId: "l3-toan-2", videoPositionSeconds: 180, videoProgress: 0.45, isCompleted: false, updatedAt: Date())
        ]
        let merged = ProgressMerger.merge(guest: progressMap, account: simulatedCloud)
        progressMap = merged
        merged.values.forEach { persistProgress($0) }
        profile.role = .student
        profile.accountEmail = email
        persistState()
        return merged.count
    }

    public func signOutToGuest() {
        profile.role = .guest
        profile.accountEmail = nil
        persistState()
    }
}

public enum AppDestination: Hashable {
    case teacher(String)
    case course(String)
    case lesson(String)
    case exercise(String)
    case joinGroup
}

@main
public struct HocCungCoApp: App {
    private let container: ModelContainer
    @StateObject private var store: AppStore

    public init() {
        let schema = Schema([PersistedStudentState.self, PersistedLessonProgress.self])
        let modelContainer = try! ModelContainer(for: schema)
        self.container = modelContainer
        _store = StateObject(wrappedValue: AppStore(config: .demo, modelContext: modelContainer.mainContext))
    }

    public var body: some Scene {
        WindowGroup {
            Group {
                if store.hasCompletedOnboarding {
                    RootTabView()
                } else {
                    OnboardingView()
                }
            }
            .environmentObject(store)
            .preferredColorScheme(store.preferredColorScheme)
        }
        .modelContainer(container)
    }
}
