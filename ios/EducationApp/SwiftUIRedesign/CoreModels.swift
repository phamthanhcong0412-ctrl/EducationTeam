import Foundation
import Combine

// MARK: - Domain Models (Teacher -> Course -> Chapter -> Lesson)

public enum ContentVisibility: String, Codable {
    case `public`
    case groupOnly
}

public enum PublicationStatus: String, Codable {
    case draft
    case published
    case archived
}

public enum OutlineFormat: String, Codable {
    case none
    case structured
    case pdf
    case docx
}

public enum YouTubeVideoStatus: String, Codable {
    case none
    case unlinkedPlaceholder
    case embeddable
    case unavailable
}

public struct Teacher: Identifiable, Codable, Hashable {
    public let id: String
    public let name: String
    public let bio: String
    public let subjectIds: [String]
    public let gradeIds: [Int]
    public let avatarAssetName: String?
    public let avatarURL: URL?
    public let isPrimary: Bool
}

public struct Subject: Identifiable, Codable, Hashable {
    public let id: String
    public let name: String
    public let shortName: String
    public let gradeIds: [Int]
    public let sfSymbol: String
}

public struct Course: Identifiable, Codable, Hashable {
    public let id: String
    public let teacherId: String
    public let subjectId: String
    public let gradeId: Int
    public let title: String
    public let description: String
    public let coverAssetName: String?
    public let coverURL: URL?
}

public struct Chapter: Identifiable, Codable, Hashable {
    public let id: String
    public let courseId: String
    public let order: Int
    public let title: String
}

public struct Attachment: Identifiable, Codable, Hashable {
    public let id: String
    public let title: String
    public let mimeType: String
    public let fileSize: String
    public let remoteURL: URL?
    public let allowDownload: Bool
}

public struct OutlineSection: Identifiable, Codable, Hashable {
    public var id: String { heading }
    public let heading: String
    public let bullets: [String]
    public let example: String?
}

public struct Outline: Identifiable, Codable, Hashable {
    public let id: String
    public let title: String
    public let format: OutlineFormat
    public let sections: [OutlineSection]
    public let pdfURL: URL?
    public let fileSize: String?
}

public struct Exercise: Identifiable, Codable, Hashable {
    public let id: String
    public let question: String
    public let options: [String]
    public let correctIndex: Int
    public let explanation: String
}

public struct Lesson: Identifiable, Codable, Hashable {
    public let id: String
    public let courseId: String
    public let chapterId: String
    public let teacherId: String
    public let order: Int
    public let title: String
    public let summary: String
    public let objectives: [String]
    public let gradeId: Int
    public let subjectId: String
    public let thumbnailAssetName: String?
    public let thumbnailURL: URL?
    public let durationLabel: String?
    public let youtubeVideoId: String?
    public let youtubeStatus: YouTubeVideoStatus
    public let youtubeNote: String?
    public let outlineId: String?
    public let attachments: [Attachment]
    public let exercises: [Exercise]
    public let visibility: ContentVisibility
    public let publicationStatus: PublicationStatus
    public let allowedGroupIds: [String]
}

public struct LessonProgress: Codable, Hashable {
    public let lessonId: String
    public var videoProgress: Double // 0...1 (tách biệt với hoàn thành)
    public var isCompleted: Bool
    public var updatedAt: Date
}

public enum LessonStatus: String {
    case notStarted = "Chưa học"
    case inProgress = "Đang học"
    case completed = "Đã hoàn thành"
}

public struct StudentProfile: Codable, Hashable {
    public var displayName: String
    public var gradeId: Int
    public var avatarSymbol: String
}

public struct StudyGroup: Identifiable, Codable, Hashable {
    public let id: String
    public let name: String
    public let teacherId: String
    public let inviteCode: String
}

// MARK: - Repository Protocol (Mock & Remote API)

public protocol LearningRepository {
    func fetchCatalog() async throws -> LearningCatalog
    func fetchOutline(id: String) async throws -> Outline?
}

public struct LearningCatalog {
    public let teachers: [Teacher]
    public let subjects: [Subject]
    public let courses: [Course]
    public let chapters: [Chapter]
    public let lessons: [Lesson]
    public let outlines: [String: Outline]
}

public final class RemoteLearningRepository: LearningRepository {
    private let baseURL: URL
    private let session: URLSession

    public init(baseURL: URL, session: URLSession = .shared) {
        self.baseURL = baseURL
        self.session = session
    }

    public func fetchCatalog() async throws -> LearningCatalog {
        // TODO: Kết nối API backend chính thức (kiểm tra quyền truy cập tại server).
        throw URLError(.resourceUnavailable)
    }

    public func fetchOutline(id: String) async throws -> Outline? {
        let url = baseURL.appendingPathComponent("outlines").appendingPathComponent(id)
        let (data, response) = try await session.data(from: url)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode(Outline.self, from: data)
    }
}

public final class MockLearningRepository: LearningRepository {
    public init() {}

    public func fetchCatalog() async throws -> LearningCatalog {
        try await Task.sleep(nanoseconds: 120_000_000)
        return Self.sampleCatalog
    }

    public func fetchOutline(id: String) async throws -> Outline? {
        Self.sampleCatalog.outlines[id]
    }

    public static let sampleCatalog: LearningCatalog = {
        let teachers = [
            Teacher(
                id: "teacher-lan",
                name: "Cô Lan",
                bio: "Giáo viên chủ nhiệm phụ trách lớp học demo từ lớp 1 đến lớp 6. Nội dung minh họa phục vụ duyệt giao diện.",
                subjectIds: ["math", "vietnamese", "science"],
                gradeIds: [1, 2, 3, 4, 5, 6],
                avatarAssetName: "teacher_lan_portrait",
                avatarURL: nil,
                isPrimary: true
            )
        ]

        let subjects = [
            Subject(id: "math", name: "Toán học", shortName: "Toán", gradeIds: [1,2,3,4,5,6], sfSymbol: "function"),
            Subject(id: "vietnamese", name: "Tiếng Việt", shortName: "Tiếng Việt", gradeIds: [1,2,3,4,5], sfSymbol: "book.fill"),
            Subject(id: "english", name: "Tiếng Anh", shortName: "Tiếng Anh", gradeIds: [1,2,3,4,5,6], sfSymbol: "globe"),
            Subject(id: "science", name: "Khoa học", shortName: "Khoa học", gradeIds: [4,5,6], sfSymbol: "leaf.fill")
        ]

        let courses = [
            Course(
                id: "course-math-4",
                teacherId: "teacher-lan",
                subjectId: "math",
                gradeId: 4,
                title: "Toán lớp 4 — Phân số nền tảng",
                description: "Các bài giảng ngắn gọn giúp học sinh hiểu bản chất phân số, cách rút gọn và so sánh dễ nhớ.",
                coverAssetName: "cover_math_editorial",
                coverURL: nil
            ),
            Course(
                id: "course-viet-4",
                teacherId: "teacher-lan",
                subjectId: "vietnamese",
                gradeId: 4,
                title: "Tiếng Việt lớp 4 — Đọc hiểu & viết đoạn",
                description: "Rèn cách đọc tìm ý chính và viết đoạn văn tả cảnh gần gũi, rõ mạch.",
                coverAssetName: "cover_vietnamese_editorial",
                coverURL: nil
            )
        ]

        let chapters = [
            Chapter(id: "ch-m4-1", courseId: "course-math-4", order: 1, title: "Khái niệm & Rút gọn phân số"),
            Chapter(id: "ch-m4-2", courseId: "course-math-4", order: 2, title: "So sánh & Vận dụng"),
            Chapter(id: "ch-v4-1", courseId: "course-viet-4", order: 1, title: "Đọc hiểu văn bản miêu tả")
        ]

        let outlines: [String: Outline] = [
            "out-m4-1": Outline(
                id: "out-m4-1",
                title: "Đề cương: Rút gọn phân số",
                format: .structured,
                sections: [
                    OutlineSection(
                        heading: "1. Quy tắc rút gọn",
                        bullets: [
                            "Tìm số tự nhiên lớn hơn 1 mà cả tử số và mẫu số đều chia hết.",
                            "Chia cả tử và mẫu cho số đó, lặp lại cho tới khi phân số tối giản."
                        ],
                        example: "6/8 = (6 : 2) / (8 : 2) = 3/4"
                    ),
                    OutlineSection(
                        heading: "2. Lưu ý dễ nhầm",
                        bullets: [
                            "Không cộng hoặc trừ cùng một số vào tử và mẫu.",
                            "Kiểm tra lại xem tử và mẫu còn chia hết cho 2, 3 hoặc 5 không."
                        ],
                        example: nil
                    )
                ],
                pdfURL: nil,
                fileSize: nil
            ),
            "out-m4-2": Outline(
                id: "out-m4-2",
                title: "Phiếu ôn tập so sánh phân số (PDF)",
                format: .pdf,
                sections: [],
                pdfURL: nil, // Gắn URL PDF thật từ server để PDFKit tải & hiển thị
                fileSize: "480 KB"
            )
        ]

        let lessons = [
            Lesson(
                id: "les-m4-1",
                courseId: "course-math-4",
                chapterId: "ch-m4-1",
                teacherId: "teacher-lan",
                order: 1,
                title: "Làm quen với phân số & cách đọc viết",
                summary: "Hiểu tử số, mẫu số qua hình ảnh chiếc bánh chia đều và tự đọc viết được phân số đơn giản.",
                objectives: [
                    "Nhận biết được tử số và mẫu số của một phân số.",
                    "Đọc và viết chính xác các phân số từ hình minh họa."
                ],
                gradeId: 4,
                subjectId: "math",
                thumbnailAssetName: "cover_math_editorial",
                thumbnailURL: nil,
                durationLabel: "10 phút",
                youtubeVideoId: nil,
                youtubeStatus: .unlinkedPlaceholder,
                youtubeNote: "Chưa gắn mã video YouTube thật cho bài minh họa này.",
                outlineId: "out-m4-1",
                attachments: [
                    Attachment(
                        id: "att-m4-1",
                        title: "Phiếu luyện đọc viết phân số.pdf",
                        mimeType: "application/pdf",
                        fileSize: "320 KB",
                        remoteURL: nil,
                        allowDownload: true
                    )
                ],
                exercises: [
                    Exercise(
                        id: "ex-1",
                        question: "Trong phân số 3/5, số nào là mẫu số?",
                        options: ["3", "5", "8"],
                        correctIndex: 1,
                        explanation: "Mẫu số nằm ở dưới gạch ngang, cho biết tổng số phần bằng nhau được chia (5)."
                    )
                ],
                visibility: .public,
                publicationStatus: .published,
                allowedGroupIds: []
            ),
            Lesson(
                id: "les-m4-2",
                courseId: "course-math-4",
                chapterId: "ch-m4-1",
                teacherId: "teacher-lan",
                order: 2,
                title: "Rút gọn phân số về dạng tối giản",
                summary: "Quy trình hai bước giúp rút gọn phân số nhanh và tránh sai sót khi chia.",
                objectives: [
                    "Nắm quy tắc chia cả tử và mẫu cho cùng một số lớn hơn 1.",
                    "Nhận biết khi nào phân số đã tối giản."
                ],
                gradeId: 4,
                subjectId: "math",
                thumbnailAssetName: "cover_math_editorial",
                thumbnailURL: nil,
                durationLabel: "12 phút",
                youtubeVideoId: nil,
                youtubeStatus: .unlinkedPlaceholder,
                youtubeNote: "Chưa gắn videoId hợp lệ — không tự tạo mã giả.",
                outlineId: "out-m4-1",
                attachments: [],
                exercises: [
                    Exercise(
                        id: "ex-2",
                        question: "Rút gọn phân số 6/9 ta được:",
                        options: ["2/3", "3/2", "1/3"],
                        correctIndex: 0,
                        explanation: "Chia cả tử và mẫu cho 3: 6:3 = 2 và 9:3 = 3."
                    )
                ],
                visibility: .public,
                publicationStatus: .published,
                allowedGroupIds: []
            ),
            Lesson(
                id: "les-m4-3",
                courseId: "course-math-4",
                chapterId: "ch-m4-2",
                teacherId: "teacher-lan",
                order: 3,
                title: "So sánh hai phân số cùng mẫu số",
                summary: "Quy tắc so sánh nhanh khi hai phân số có chung mẫu số và ví dụ thực tế.",
                objectives: [
                    "So sánh được phân số cùng mẫu số chính xác."
                ],
                gradeId: 4,
                subjectId: "math",
                thumbnailAssetName: "cover_math_editorial",
                thumbnailURL: nil,
                durationLabel: "8 phút",
                youtubeVideoId: nil,
                youtubeStatus: .none,
                youtubeNote: nil,
                outlineId: "out-m4-2",
                attachments: [],
                exercises: [],
                visibility: .public,
                publicationStatus: .published,
                allowedGroupIds: []
            ),
            Lesson(
                id: "les-v4-1",
                courseId: "course-viet-4",
                chapterId: "ch-v4-1",
                teacherId: "teacher-lan",
                order: 1,
                title: "Cách tìm ý chính khi đọc đoạn văn",
                summary: "Mẹo gạch chân câu chủ đề và từ khóa giúp con trả lời đúng câu hỏi đọc hiểu.",
                objectives: [
                    "Xác định được câu chủ đề của đoạn văn ngắn.",
                    "Tóm tắt nội dung đoạn bằng 1 câu."
                ],
                gradeId: 4,
                subjectId: "vietnamese",
                thumbnailAssetName: "cover_vietnamese_editorial",
                thumbnailURL: nil,
                durationLabel: "11 phút",
                youtubeVideoId: nil,
                youtubeStatus: .unlinkedPlaceholder,
                youtubeNote: "Chưa gắn liên kết YouTube chính thức cho bản demo.",
                outlineId: nil,
                attachments: [],
                exercises: [],
                visibility: .public,
                publicationStatus: .published,
                allowedGroupIds: []
            )
        ]

        return LearningCatalog(
            teachers: teachers,
            subjects: subjects,
            courses: courses,
            chapters: chapters,
            lessons: lessons,
            outlines: outlines
        )
    }()
}

// MARK: - Observable Store with Local Persistence (UserDefaults)

@MainActor
public final class LearningStore: ObservableObject {
    @Published public var profile: StudentProfile
    @Published public var catalog: LearningCatalog = LearningCatalog(
        teachers: [], subjects: [], courses: [], chapters: [], lessons: [], outlines: [:]
    )
    @Published public var savedLessonIds: Set<String>
    @Published public var progressMap: [String: LessonProgress]
    @Published public var joinedGroupIds: Set<String> = []
    @Published public var followedTeacherIds: Set<String> = ["teacher-lan"]
    @Published public var isLoading = false
    @Published public var isOffline = false
    @Published public var errorMessage: String?

    private let repository: LearningRepository
    private let defaults = UserDefaults.standard

    private enum Keys {
        static let gradeId = "hocCungCo.gradeId"
        static let savedLessons = "hocCungCo.savedLessonIds"
        static let progressMap = "hocCungCo.progressMap"
    }

    public init(repository: LearningRepository = MockLearningRepository()) {
        self.repository = repository
        let storedGrade = defaults.integer(forKey: Keys.gradeId)
        self.profile = StudentProfile(
            displayName: "Minh Anh",
            gradeId: (1...6).contains(storedGrade) ? storedGrade : 4,
            avatarSymbol: "person.crop.circle.fill"
        )
        let savedArray = defaults.stringArray(forKey: Keys.savedLessons) ?? []
        self.savedLessonIds = Set(savedArray)

        if let data = defaults.data(forKey: Keys.progressMap),
           let decoded = try? JSONDecoder().decode([String: LessonProgress].self, from: data) {
            self.progressMap = decoded
        } else {
            self.progressMap = [:]
        }
    }

    public func loadCatalog() async {
        isLoading = true
        errorMessage = nil
        do {
            catalog = try await repository.fetchCatalog()
        } catch {
            errorMessage = "Không thể tải danh sách bài giảng. Vui lòng thử lại."
        }
        isLoading = false
    }

    /// Đổi khối lớp KHÔNG xóa bài đã lưu hay lịch sử tiến độ.
    public func selectGrade(_ gradeId: Int) {
        guard (1...6).contains(gradeId) else { return }
        profile.gradeId = gradeId
        defaults.set(gradeId, forKey: Keys.gradeId)
    }

    public func toggleSave(lessonId: String) {
        if savedLessonIds.contains(lessonId) {
            savedLessonIds.remove(lessonId)
        } else {
            savedLessonIds.insert(lessonId)
        }
        defaults.set(Array(savedLessonIds), forKey: Keys.savedLessons)
    }

    public func toggleFollow(teacherId: String) {
        if followedTeacherIds.contains(teacherId) {
            followedTeacherIds.remove(teacherId)
        } else {
            followedTeacherIds.insert(teacherId)
        }
    }

    /// Chỉ đánh dấu hoàn thành khi học sinh chủ động bấm nút "Đánh dấu đã học".
    public func toggleCompleted(lessonId: String) {
        var entry = progressMap[lessonId] ?? LessonProgress(
            lessonId: lessonId,
            videoProgress: 0,
            isCompleted: false,
            updatedAt: Date()
        )
        entry.isCompleted.toggle()
        entry.updatedAt = Date()
        progressMap[lessonId] = entry
        persistProgress()
    }

    public func recordVideoWatch(lessonId: String, progress: Double) {
        var entry = progressMap[lessonId] ?? LessonProgress(
            lessonId: lessonId,
            videoProgress: 0,
            isCompleted: false,
            updatedAt: Date()
        )
        entry.videoProgress = max(entry.videoProgress, min(1.0, progress))
        entry.updatedAt = Date()
        progressMap[lessonId] = entry
        persistProgress()
    }

    public func status(for lessonId: String) -> LessonStatus {
        guard let p = progressMap[lessonId] else { return .notStarted }
        if p.isCompleted { return .completed }
        return .inProgress
    }

    public func accessibleLessons() -> [Lesson] {
        catalog.lessons.filter { lesson in
            guard lesson.publicationStatus == .published else { return false }
            if lesson.visibility == .public { return true }
            return !joinedGroupIds.isDisjoint(with: lesson.allowedGroupIds)
        }
    }

    private func persistProgress() {
        if let data = try? JSONEncoder().encode(progressMap) {
            defaults.set(data, forKey: Keys.progressMap)
        }
    }
}
