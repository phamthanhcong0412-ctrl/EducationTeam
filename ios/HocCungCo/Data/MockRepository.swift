import Foundation

/// Illustrative mock repository covering Grades 1–6 (14+ published lessons, 1 draft, 1 archived),
/// 1 primary teacher + 2 illustrative teachers, structured outlines, PDF documents,
/// all 3 exercise types, and group-only invite codes.
public final class MockRepository: LearningRepository, @unchecked Sendable {
    public var simulationMode: NetworkSimulationMode = .normal

    public init(simulationMode: NetworkSimulationMode = .normal) {
        self.simulationMode = simulationMode
    }

    private func simulateNetwork() async throws {
        switch simulationMode {
        case .normal:
            return
        case .slow:
            try await Task.sleep(nanoseconds: 650_000_000)
        case .offline:
            throw AppError.offline
        case .error:
            throw AppError.serverUnavailable
        }
    }

    public func fetchGrades() async throws -> [GradeLevel] {
        try await simulateNetwork()
        return MockCatalog.grades
    }

    public func fetchSubjects(gradeId: Int?) async throws -> [Subject] {
        try await simulateNetwork()
        guard let gradeId else { return MockCatalog.subjects }
        return MockCatalog.subjects.filter { $0.gradeIds.contains(gradeId) }
    }

    public func fetchTeachers() async throws -> [Teacher] {
        try await simulateNetwork()
        return MockCatalog.teachers
    }

    public func fetchTeacher(id: String) async throws -> Teacher {
        try await simulateNetwork()
        guard let teacher = MockCatalog.teachers.first(where: { $0.id == id }) else {
            throw AppError.notFound
        }
        return teacher
    }

    public func fetchCourses(teacherId: String?, gradeId: Int?, subjectId: String?) async throws -> [Course] {
        try await simulateNetwork()
        return MockCatalog.courses.filter { c in
            if let teacherId, c.teacherId != teacherId { return false }
            if let gradeId, c.gradeId != gradeId { return false }
            if let subjectId, c.subjectId != subjectId { return false }
            return true
        }
    }

    public func fetchCourse(id: String) async throws -> (Course, [Chapter], [Lesson]) {
        try await simulateNetwork()
        guard let course = MockCatalog.courses.first(where: { $0.id == id }) else {
            throw AppError.notFound
        }
        let chapters = MockCatalog.chapters.filter { $0.courseId == id }.sorted { $0.order < $1.order }
        let lessons = MockCatalog.lessons.filter { $0.courseId == id }.sorted { $0.order < $1.order }
        return (course, chapters, lessons)
    }

    public func fetchLessons(
        filter: LessonFilter,
        joinedGroupIds: Set<String>,
        page: Int = 1,
        pageSize: Int = 20
    ) async throws -> PaginatedResponse<Lesson> {
        try await simulateNetwork()
        let query = filter.query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        let matched = MockCatalog.lessons.filter { lesson in
            guard AccessControl.isAccessible(lesson, joinedGroupIds: joinedGroupIds) else { return false }
            if let g = filter.gradeId, lesson.gradeId != g { return false }
            if let s = filter.subjectId, lesson.subjectId != s { return false }
            if let t = filter.teacherId, lesson.teacherId != t { return false }
            if filter.requireVideo && lesson.youtubeVideoId == nil && lesson.youtubeUnavailableNote == nil { return false }
            if filter.requireOutline && lesson.outlineId == nil { return false }
            if filter.requireExercise && lesson.exerciseSetId == nil { return false }
            if filter.requirePDF {
                let outlineIsPDF = lesson.outlineId.flatMap { MockCatalog.outlines[$0]?.format == .pdf } ?? false
                let hasPDFAttachment = lesson.attachments.contains(where: \.isPDF)
                if !outlineIsPDF && !hasPDFAttachment { return false }
            }
            if !query.isEmpty {
                let text = "\(lesson.title) \(lesson.summary)".lowercased()
                if !text.contains(query) { return false }
            }
            return true
        }

        let start = max(0, (page - 1) * pageSize)
        let end = min(matched.count, start + pageSize)
        let slice = start < end ? Array(matched[start..<end]) : []
        return PaginatedResponse(items: slice, page: page, pageSize: pageSize, hasMore: end < matched.count)
    }

    public func fetchLesson(id: String, joinedGroupIds: Set<String>) async throws -> Lesson {
        try await simulateNetwork()
        guard let lesson = MockCatalog.lessons.first(where: { $0.id == id }) else {
            throw AppError.notFound
        }
        guard lesson.publicationStatus == .published else {
            throw AppError.notFound
        }
        guard AccessControl.isAccessible(lesson, joinedGroupIds: joinedGroupIds) else {
            throw AppError.forbiddenGroupContent
        }
        return lesson
    }

    public func fetchOutline(id: String) async throws -> Outline {
        try await simulateNetwork()
        guard let outline = MockCatalog.outlines[id] else { throw AppError.notFound }
        return outline
    }

    public func fetchExercises(lessonId: String) async throws -> [Exercise] {
        try await simulateNetwork()
        guard let lesson = MockCatalog.lessons.first(where: { $0.id == lessonId }),
              let setId = lesson.exerciseSetId else { return [] }
        return MockCatalog.exercises[setId] ?? []
    }

    public func lookupStudyGroup(inviteCode: String, joinedGroupIds: Set<String>) async throws -> StudyGroup {
        try await simulateNetwork()
        let code = inviteCode.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard let group = MockCatalog.studyGroups.first(where: { $0.inviteCode.uppercased() == code }) else {
            throw AppError.invalidInviteCode
        }
        if group.isExpired { throw AppError.expiredInviteCode }
        if joinedGroupIds.contains(group.id) { throw AppError.alreadyInGroup }
        return group
    }

    public func joinStudyGroup(inviteCode: String) async throws -> StudyGroup {
        try await simulateNetwork()
        let code = inviteCode.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard let group = MockCatalog.studyGroups.first(where: { $0.inviteCode.uppercased() == code }), !group.isExpired else {
            throw AppError.invalidInviteCode
        }
        return group
    }

    public func syncLessonProgress(_ progress: LessonProgress) async throws {
        try await simulateNetwork()
    }
}

// MARK: - Illustrative Catalog (Grades 1–6)

public enum MockCatalog {
    public static let grades: [GradeLevel] = [
        GradeLevel(id: 1, label: "Lớp 1", subtitle: "Làm quen chữ & số"),
        GradeLevel(id: 2, label: "Lớp 2", subtitle: "Tính nhẩm & đọc hiểu"),
        GradeLevel(id: 3, label: "Lớp 3", subtitle: "Bảng nhân chia & tập làm văn"),
        GradeLevel(id: 4, label: "Lớp 4", subtitle: "Phân số & khoa học"),
        GradeLevel(id: 5, label: "Lớp 5", subtitle: "Số thập phân & ôn chuyển cấp"),
        GradeLevel(id: 6, label: "Lớp 6", subtitle: "Số tự nhiên & Ngữ văn")
    ]

    public static let subjects: [Subject] = [
        Subject(id: "toan", name: "Toán học", shortName: "Toán", gradeIds: [1,2,3,4,5,6], sfSymbol: "function", accentHex: "#4F63E6"),
        Subject(id: "tieng-viet", name: "Tiếng Việt", shortName: "Tiếng Việt", gradeIds: [1,2,3,4,5], sfSymbol: "book.closed.fill", accentHex: "#22A99A"),
        Subject(id: "ngu-van", name: "Ngữ văn", shortName: "Ngữ văn", gradeIds: [6], sfSymbol: "text.book.closed.fill", accentHex: "#22A99A"),
        Subject(id: "tieng-anh", name: "Tiếng Anh", shortName: "Tiếng Anh", gradeIds: [3,4,5,6], sfSymbol: "character.bubble.fill", accentHex: "#E07A5F"),
        Subject(id: "khoa-hoc", name: "Khoa học tự nhiên", shortName: "Khoa học", gradeIds: [4,5,6], sfSymbol: "leaf.fill", accentHex: "#2A9D8F")
    ]

    public static let teachers: [Teacher] = [
        Teacher(
            id: "teacher-lan",
            name: "Cô Nguyễn Thị Lan",
            title: "Giáo viên Tiểu học — Toán & Tiếng Việt",
            avatarURL: "teacher_lan",
            bio: "Cô Lan chia sẻ các bài giảng ngắn gọn, gần gũi cùng đề cương và phiếu luyện tập minh họa giúp học sinh tự ôn bài nhẹ nhàng tại nhà.",
            subjectIds: ["toan", "tieng-viet"],
            gradeIds: [1,2,3,4,5],
            isPrimary: true
        ),
        Teacher(
            id: "teacher-minh",
            name: "Thầy Trần Quang Minh",
            title: "Giáo viên minh họa — Toán & Khoa học",
            avatarURL: "teacher_minh",
            bio: "Hồ sơ giáo viên minh họa kiểm thử khả năng mở rộng nhiều giáo viên cho lớp 4 đến lớp 6.",
            subjectIds: ["toan", "khoa-hoc"],
            gradeIds: [4,5,6],
            isPrimary: false
        ),
        Teacher(
            id: "teacher-huong",
            name: "Cô Lê Thu Hương",
            title: "Giáo viên minh họa — Tiếng Việt, Ngữ văn & Tiếng Anh",
            avatarURL: "teacher_huong",
            bio: "Hồ sơ giáo viên minh họa chia sẻ bài đọc hiểu, tập làm văn và từ vựng Tiếng Anh cơ bản.",
            subjectIds: ["tieng-viet", "ngu-van", "tieng-anh"],
            gradeIds: [1,2,3,4,5,6],
            isPrimary: false
        )
    ]

    public static let studyGroups: [StudyGroup] = [
        StudyGroup(
            id: "group-3a",
            inviteCode: "LOP3A-2026",
            teacherId: "teacher-lan",
            name: "Nhóm Ôn Toán Lớp 3A — Cô Lan",
            gradeId: 3,
            description: "Nhóm ôn tập cuối tuần dành cho học sinh lớp 3A (luồng minh họa).",
            isExpired: false
        ),
        StudyGroup(
            id: "group-5m",
            inviteCode: "TOAN5-2026",
            teacherId: "teacher-minh",
            name: "Nhóm Toán Chuyển Cấp Lớp 5 — Thầy Minh",
            gradeId: 5,
            description: "Nhóm ôn số thập phân và hình học lớp 5 (luồng minh họa).",
            isExpired: false
        ),
        StudyGroup(
            id: "group-expired",
            inviteCode: "HET-HAN-2025",
            teacherId: "teacher-lan",
            name: "Nhóm Hè 2025 — Cô Lan",
            gradeId: 2,
            description: "Mã mời đã hết hiệu lực.",
            isExpired: true
        )
    ]

    public static let courses: [Course] = [
        Course(id: "course-g1-toan", teacherId: "teacher-lan", title: "Toán lớp 1 — Phép cộng, trừ cơ bản", description: "Làm quen phép cộng trừ trong phạm vi 10.", coverURL: nil, gradeId: 1, subjectId: "toan", chapterIds: ["ch-g1-1"]),
        Course(id: "course-g1-tv", teacherId: "teacher-lan", title: "Tiếng Việt lớp 1 — Thanh điệu & ghép vần", description: "Phân biệt 6 thanh điệu và đọc tiếng ngắn.", coverURL: nil, gradeId: 1, subjectId: "tieng-viet", chapterIds: ["ch-g1-tv"]),
        Course(id: "course-g2-toan", teacherId: "teacher-lan", title: "Toán lớp 2 — Cộng trừ có nhớ", description: "Tách số tròn chục và đặt tính chính xác.", coverURL: nil, gradeId: 2, subjectId: "toan", chapterIds: ["ch-g2-1"]),
        Course(id: "course-g2-tv", teacherId: "teacher-huong", title: "Tiếng Việt lớp 2 — Đọc hiểu ngắn", description: "Luyện đọc câu chuyện ấm áp và trả lời câu hỏi.", coverURL: nil, gradeId: 2, subjectId: "tieng-viet", chapterIds: ["ch-g2-tv"]),
        Course(id: "course-g3-toan", teacherId: "teacher-lan", title: "Toán lớp 3 — Bảng nhân & Chu vi", description: "Trọng tâm bảng nhân 6, chu vi hình chữ nhật và phiếu nhóm 3A.", coverURL: nil, gradeId: 3, subjectId: "toan", chapterIds: ["ch-g3-1", "ch-g3-2"]),
        Course(id: "course-g4-toan", teacherId: "teacher-minh", title: "Toán lớp 4 — Phân số", description: "Hiểu bản chất và rút gọn phân số tối giản.", coverURL: nil, gradeId: 4, subjectId: "toan", chapterIds: ["ch-g4-1"]),
        Course(id: "course-g4-tv", teacherId: "teacher-lan", title: "Tiếng Việt lớp 4 — Văn miêu tả cây cối", description: "Lập dàn ý 3 phần cho bài văn tả cây cối.", coverURL: nil, gradeId: 4, subjectId: "tieng-viet", chapterIds: ["ch-g4-tv"]),
        Course(id: "course-g5-toan", teacherId: "teacher-minh", title: "Toán lớp 5 — Số thập phân", description: "Đặt tính cộng trừ số thập phân thẳng dấu phẩy.", coverURL: nil, gradeId: 5, subjectId: "toan", chapterIds: ["ch-g5-1"]),
        Course(id: "course-g5-kh", teacherId: "teacher-minh", title: "Khoa học lớp 5 — Vòng tuần hoàn nước", description: "Bay hơi, ngưng tụ và bảo vệ nguồn nước.", coverURL: nil, gradeId: 5, subjectId: "khoa-hoc", chapterIds: ["ch-g5-kh"]),
        Course(id: "course-g6-toan", teacherId: "teacher-minh", title: "Toán lớp 6 — Tập hợp số tự nhiên", description: "Cách viết tập hợp, ký hiệu thuộc và không thuộc.", coverURL: nil, gradeId: 6, subjectId: "toan", chapterIds: ["ch-g6-1"]),
        Course(id: "course-g6-nv", teacherId: "teacher-huong", title: "Ngữ văn lớp 6 — Truyền thuyết Việt Nam", description: "Tìm hiểu truyện Thánh Gióng và đặc trưng truyền thuyết.", coverURL: nil, gradeId: 6, subjectId: "ngu-van", chapterIds: ["ch-g6-nv"])
    ]

    public static let chapters: [Chapter] = [
        Chapter(id: "ch-g1-1", courseId: "course-g1-toan", title: "Chương 1: Phép cộng trong phạm vi 10", order: 1, lessonIds: ["l1-toan-1"]),
        Chapter(id: "ch-g1-tv", courseId: "course-g1-tv", title: "Chương 1: 6 thanh điệu Tiếng Việt", order: 1, lessonIds: ["l1-tv-1"]),
        Chapter(id: "ch-g2-1", courseId: "course-g2-toan", title: "Chương 1: Phép cộng có nhớ qua 10", order: 1, lessonIds: ["l2-toan-1"]),
        Chapter(id: "ch-g2-tv", courseId: "course-g2-tv", title: "Chương 1: Truyện đọc hiểu", order: 1, lessonIds: ["l2-tv-1"]),
        Chapter(id: "ch-g3-1", courseId: "course-g3-toan", title: "Chương 1: Bảng nhân 6 & Chu vi", order: 1, lessonIds: ["l3-toan-1", "l3-toan-2"]),
        Chapter(id: "ch-g3-2", courseId: "course-g3-toan", title: "Chương 2: Ôn tập nhóm 3A", order: 2, lessonIds: ["l3-toan-group"]),
        Chapter(id: "ch-g4-1", courseId: "course-g4-toan", title: "Chương 1: Rút gọn phân số", order: 1, lessonIds: ["l4-toan-1"]),
        Chapter(id: "ch-g4-tv", courseId: "course-g4-tv", title: "Chương 1: Dàn ý tả cây cối", order: 1, lessonIds: ["l4-tv-1"]),
        Chapter(id: "ch-g5-1", courseId: "course-g5-toan", title: "Chương 1: Cộng trừ số thập phân", order: 1, lessonIds: ["l5-toan-1"]),
        Chapter(id: "ch-g5-kh", courseId: "course-g5-kh", title: "Chương 1: Nước trong tự nhiên", order: 1, lessonIds: ["l5-kh-1"]),
        Chapter(id: "ch-g6-1", courseId: "course-g6-toan", title: "Chương 1: Tập hợp số tự nhiên", order: 1, lessonIds: ["l6-toan-1"]),
        Chapter(id: "ch-g6-nv", courseId: "course-g6-nv", title: "Chương 1: Truyền thuyết", order: 1, lessonIds: ["l6-nv-1"])
    ]

    public static let outlines: [String: Outline] = [
        "out-l1-toan-1": Outline(
            id: "out-l1-toan-1",
            title: "Đề cương: Phép cộng trong phạm vi 10",
            format: .structured,
            structuredContent: [
                StructuredOutlineSection(
                    heading: "1. Ý nghĩa phép cộng",
                    bullets: ["Gộp hai nhóm đồ vật dùng dấu cộng (+).", "Giữ số lớn hơn trong đầu rồi đếm thêm."],
                    example: "Có 3 quả táo, thêm 2 quả táo nữa → 3 + 2 = 5."
                )
            ],
            fileURL: nil, fileSize: nil, allowDownload: false
        ),
        "out-l3-toan-1": Outline(
            id: "out-l3-toan-1",
            title: "Đề cương: Bảng nhân 6 & Gấp một số lên nhiều lần",
            format: .structured,
            structuredContent: [
                StructuredOutlineSection(
                    heading: "1. Bảng nhân 6 trọng tâm",
                    bullets: ["6 × 4 = 24 | 6 × 6 = 36 | 6 × 7 = 42 | 6 × 8 = 48 | 6 × 9 = 54."],
                    example: nil
                ),
                StructuredOutlineSection(
                    heading: "2. Gấp một số lên nhiều lần",
                    bullets: ["Lấy số đó nhân với số lần."],
                    example: "Đoạn AB dài 4 cm, CD dài gấp 6 lần AB → 4 × 6 = 24 cm."
                )
            ],
            fileURL: nil, fileSize: nil, allowDownload: false
        ),
        "out-l4-tv-1": Outline(
            id: "out-l4-tv-1",
            title: "Đề cương PDF: Cấu tạo bài văn tả cây cối",
            format: .pdf,
            structuredContent: nil,
            fileURL: "DeCuongMau.pdf",
            fileSize: "510 KB",
            allowDownload: true
        ),
        "out-l6-nv-1": Outline(
            id: "out-l6-nv-1",
            title: "Đề cương Word: Truyền thuyết Thánh Gióng (.docx)",
            format: .docx,
            structuredContent: nil,
            fileURL: "thanh-giong.docx",
            fileSize: "84 KB",
            allowDownload: true
        )
    ]

    private static let sampleDate = Date(timeIntervalSince1970: 1_789_000_000)

    public static let lessons: [Lesson] = [
        // Lớp 1 (2 bài)
        Lesson(id: "l1-toan-1", courseId: "course-g1-toan", chapterId: "ch-g1-1", teacherId: "teacher-lan", gradeId: 1, subjectId: "toan", title: "Phép cộng trong phạm vi 10", summary: "Cùng cô Lan đếm hình ảnh để hiểu phép cộng trong phạm vi 10.", objectives: ["Hiểu ý nghĩa phép cộng", "Tính đúng trong phạm vi 10"], thumbnailURL: nil, youtubeVideoId: nil, youtubeUnavailableNote: "Video bài giảng minh họa chưa gắn liên kết YouTube thật.", outlineId: "out-l1-toan-1", attachments: [Attachment(id: "att-l1-1", title: "Phiếu tập đếm lớp 1 (PDF)", fileURL: "DeCuongMau.pdf", mimeType: "application/pdf", fileSize: "310 KB", allowDownload: true, isBrokenDemo: false)], exerciseSetId: "ex-l1-toan-1", visibility: .public, allowedGroupIds: [], publicationStatus: .published, publishedAt: sampleDate, order: 1, audioGuideText: "Chào con! Hôm nay cô Lan hướng dẫn bài Phép cộng trong phạm vi 10."),
        Lesson(id: "l1-tv-1", courseId: "course-g1-tv", chapterId: "ch-g1-tv", teacherId: "teacher-lan", gradeId: 1, subjectId: "tieng-viet", title: "Nhận biết 6 thanh điệu Tiếng Việt", summary: "Phân biệt thanh ngang, huyền, sắc, hỏi, ngã, nặng qua từ gần gũi.", objectives: ["Đọc đúng 6 thanh điệu"], thumbnailURL: nil, youtubeVideoId: nil, youtubeUnavailableNote: "Video minh họa chưa liên kết YouTube.", outlineId: nil, attachments: [], exerciseSetId: "ex-l1-toan-1", visibility: .public, allowedGroupIds: [], publicationStatus: .published, publishedAt: sampleDate, order: 1, audioGuideText: "Con hãy luyện đọc 6 thanh điệu cùng cô nhé."),
        // Lớp 2 (2 bài)
        Lesson(id: "l2-toan-1", courseId: "course-g2-toan", chapterId: "ch-g2-1", teacherId: "teacher-lan", gradeId: 2, subjectId: "toan", title: "Phép cộng có nhớ qua 10", summary: "Tách số để cộng tròn chục thật nhanh.", objectives: ["Biết tách số tròn chục", "Tính đúng phép cộng có nhớ"], thumbnailURL: nil, youtubeVideoId: nil, youtubeUnavailableNote: "Video minh họa chưa liên kết YouTube.", outlineId: nil, attachments: [], exerciseSetId: "ex-l1-toan-1", visibility: .public, allowedGroupIds: [], publicationStatus: .published, publishedAt: sampleDate, order: 1, audioGuideText: "Hôm nay con học phép cộng có nhớ qua 10."),
        Lesson(id: "l2-tv-1", courseId: "course-g2-tv", chapterId: "ch-g2-tv", teacherId: "teacher-huong", gradeId: 2, subjectId: "tieng-viet", title: "Đọc hiểu: Bông hoa cúc trắng (Không có bài tập)", summary: "Bài đọc hiểu minh họa trạng thái chưa có bộ câu hỏi luyện tập.", objectives: ["Đọc trơn ngắt nghỉ đúng dấu câu"], thumbnailURL: nil, youtubeVideoId: nil, youtubeUnavailableNote: nil, outlineId: nil, attachments: [Attachment(id: "att-l2-1", title: "Bản đọc truyện (Chỉ xem trực tuyến)", fileURL: "DeCuongMau.pdf", mimeType: "application/pdf", fileSize: "280 KB", allowDownload: false, isBrokenDemo: false)], exerciseSetId: nil, visibility: .public, allowedGroupIds: [], publicationStatus: .published, publishedAt: sampleDate, order: 1, audioGuideText: nil),
        // Lớp 3 (3 bài: công khai + video lỗi + nhóm 3A)
        Lesson(id: "l3-toan-1", courseId: "course-g3-toan", chapterId: "ch-g3-1", teacherId: "teacher-lan", gradeId: 3, subjectId: "toan", title: "Bảng nhân 6 và bài toán gấp một số lên nhiều lần", summary: "Bài học mẫu đầy đủ đề cương, PDF tải offline và đủ cả 3 dạng luyện tập.", objectives: ["Thuộc bảng nhân 6", "Giải toán gấp một số lên nhiều lần"], thumbnailURL: nil, youtubeVideoId: "M7lc1UVf-VE", youtubeUnavailableNote: nil, outlineId: "out-l3-toan-1", attachments: [Attachment(id: "att-l3-1", title: "Bảng nhân 6 & Phiếu ôn tập (PDF)", fileURL: "DeCuongMau.pdf", mimeType: "application/pdf", fileSize: "390 KB", allowDownload: true, isBrokenDemo: false)], exerciseSetId: "ex-l3-toan-1", visibility: .public, allowedGroupIds: [], publicationStatus: .published, publishedAt: sampleDate, order: 1, audioGuideText: nil),
        Lesson(id: "l3-toan-2", courseId: "course-g3-toan", chapterId: "ch-g3-1", teacherId: "teacher-lan", gradeId: 3, subjectId: "toan", title: "Chu vi hình chữ nhật và hình vuông", summary: "Áp dụng công thức P = (a + b) × 2 và P = a × 4.", objectives: ["Tính đúng chu vi hai hình cơ bản"], thumbnailURL: nil, youtubeVideoId: nil, youtubeUnavailableNote: "Video này minh họa trạng thái video không cho phép nhúng hoặc đã bị gỡ.", outlineId: "out-l3-toan-1", attachments: [], exerciseSetId: "ex-l3-toan-1", visibility: .public, allowedGroupIds: [], publicationStatus: .published, publishedAt: sampleDate, order: 2, audioGuideText: nil),
        Lesson(id: "l3-toan-group", courseId: "course-g3-toan", chapterId: "ch-g3-2", teacherId: "teacher-lan", gradeId: 3, subjectId: "toan", title: "Phiếu ôn cuối tuần — Nhóm 3A (Nội dung riêng)", summary: "Chỉ hiển thị khi học sinh đã tham gia nhóm Ôn Toán Lớp 3A (mã LOP3A-2026).", objectives: ["Ôn tổng hợp bảng nhân 6"], thumbnailURL: nil, youtubeVideoId: nil, youtubeUnavailableNote: nil, outlineId: "out-l4-tv-1", attachments: [], exerciseSetId: "ex-l3-toan-1", visibility: .groupOnly, allowedGroupIds: ["group-3a"], publicationStatus: .published, publishedAt: sampleDate, order: 3, audioGuideText: nil),
        // Lớp 4 (2 bài)
        Lesson(id: "l4-toan-1", courseId: "course-g4-toan", chapterId: "ch-g4-1", teacherId: "teacher-minh", gradeId: 4, subjectId: "toan", title: "Rút gọn phân số về phân số tối giản", summary: "Chia cả tử số và mẫu số cho cùng một số tự nhiên lớn hơn 1.", objectives: ["Rút gọn phân số chính xác"], thumbnailURL: nil, youtubeVideoId: nil, youtubeUnavailableNote: "Video minh họa chưa liên kết YouTube.", outlineId: "out-l3-toan-1", attachments: [], exerciseSetId: "ex-l3-toan-1", visibility: .public, allowedGroupIds: [], publicationStatus: .published, publishedAt: sampleDate, order: 1, audioGuideText: nil),
        Lesson(id: "l4-tv-1", courseId: "course-g4-tv", chapterId: "ch-g4-tv", teacherId: "teacher-lan", gradeId: 4, subjectId: "tieng-viet", title: "Cấu tạo bài văn tả cây cối (Chỉ PDF)", summary: "Bài giảng chỉ gồm tài liệu PDF có thể phóng to và tải đọc offline.", objectives: ["Nắm bố cục 3 phần bài văn tả cây cối"], thumbnailURL: nil, youtubeVideoId: nil, youtubeUnavailableNote: nil, outlineId: "out-l4-tv-1", attachments: [Attachment(id: "att-l4-pdf", title: "Đề cương tả cây cối (PDF)", fileURL: "DeCuongMau.pdf", mimeType: "application/pdf", fileSize: "510 KB", allowDownload: true, isBrokenDemo: false)], exerciseSetId: nil, visibility: .public, allowedGroupIds: [], publicationStatus: .published, publishedAt: sampleDate, order: 1, audioGuideText: nil),
        // Lớp 5 (2 bài)
        Lesson(id: "l5-toan-1", courseId: "course-g5-toan", chapterId: "ch-g5-1", teacherId: "teacher-minh", gradeId: 5, subjectId: "toan", title: "Cộng và trừ số thập phân", summary: "Đặt dấu phẩy thẳng cột và kiểm tra xử lý lỗi tệp hỏng.", objectives: ["Cộng trừ số thập phân không nhầm hàng"], thumbnailURL: nil, youtubeVideoId: nil, youtubeUnavailableNote: "Video minh họa chưa liên kết YouTube.", outlineId: "out-l3-toan-1", attachments: [Attachment(id: "att-l5-broken", title: "Tệp lỗi minh họa (Kiểm tra lỗi PDF)", fileURL: "broken.pdf", mimeType: "application/pdf", fileSize: "120 KB", allowDownload: true, isBrokenDemo: true)], exerciseSetId: "ex-l3-toan-1", visibility: .public, allowedGroupIds: [], publicationStatus: .published, publishedAt: sampleDate, order: 1, audioGuideText: nil),
        Lesson(id: "l5-kh-1", courseId: "course-g5-kh", chapterId: "ch-g5-kh", teacherId: "teacher-minh", gradeId: 5, subjectId: "khoa-hoc", title: "Vòng tuần hoàn của nước", summary: "Bay hơi, ngưng tụ tạo mây và mưa rơi.", objectives: ["Mô tả vòng tuần hoàn nước"], thumbnailURL: nil, youtubeVideoId: nil, youtubeUnavailableNote: nil, outlineId: "out-l3-toan-1", attachments: [], exerciseSetId: "ex-l3-toan-1", visibility: .public, allowedGroupIds: [], publicationStatus: .published, publishedAt: sampleDate, order: 1, audioGuideText: nil),
        // Lớp 6 (2 bài)
        Lesson(id: "l6-toan-1", courseId: "course-g6-toan", chapterId: "ch-g6-1", teacherId: "teacher-minh", gradeId: 6, subjectId: "toan", title: "Tập hợp và phần tử của tập hợp số tự nhiên", summary: "Liệt kê phần tử và dùng ký hiệu thuộc (∈), không thuộc (∉).", objectives: ["Phân biệt tập hợp N và N*"], thumbnailURL: nil, youtubeVideoId: nil, youtubeUnavailableNote: "Video minh họa chưa liên kết YouTube.", outlineId: "out-l3-toan-1", attachments: [], exerciseSetId: "ex-l3-toan-1", visibility: .public, allowedGroupIds: [], publicationStatus: .published, publishedAt: sampleDate, order: 1, audioGuideText: nil),
        Lesson(id: "l6-nv-1", courseId: "course-g6-nv", chapterId: "ch-g6-nv", teacherId: "teacher-huong", gradeId: 6, subjectId: "ngu-van", title: "Truyền thuyết Thánh Gióng (Đề cương Word)", summary: "Minh họa xử lý tài liệu .docx chưa hỗ trợ xem trực tiếp.", objectives: ["Hiểu ý nghĩa chi tiết kỳ ảo"], thumbnailURL: nil, youtubeVideoId: nil, youtubeUnavailableNote: nil, outlineId: "out-l6-nv-1", attachments: [Attachment(id: "att-l6-docx", title: "Phiếu soạn bài Thánh Gióng (.docx)", fileURL: "thanh-giong.docx", mimeType: "application/vnd.openxmlformats-officedocument.wordprocessingml.document", fileSize: "84 KB", allowDownload: true, isBrokenDemo: false)], exerciseSetId: "ex-l3-toan-1", visibility: .public, allowedGroupIds: [], publicationStatus: .published, publishedAt: sampleDate, order: 1, audioGuideText: nil),
        // Draft (ẩn với học sinh) & Archived (bị gỡ)
        Lesson(id: "l3-draft", courseId: "course-g3-toan", chapterId: "ch-g3-1", teacherId: "teacher-lan", gradeId: 3, subjectId: "toan", title: "[Draft] Bảng chia 6", summary: "Bản nháp không hiển thị.", objectives: [], thumbnailURL: nil, youtubeVideoId: nil, youtubeUnavailableNote: nil, outlineId: nil, attachments: [], exerciseSetId: nil, visibility: .public, allowedGroupIds: [], publicationStatus: .draft, publishedAt: sampleDate, order: 99, audioGuideText: nil),
        Lesson(id: "l3-archived", courseId: "course-g3-toan", chapterId: "ch-g3-1", teacherId: "teacher-lan", gradeId: 3, subjectId: "toan", title: "Phiếu ôn cũ (Đã gỡ)", summary: "Bài đã ngừng xuất bản.", objectives: [], thumbnailURL: nil, youtubeVideoId: nil, youtubeUnavailableNote: nil, outlineId: nil, attachments: [], exerciseSetId: nil, visibility: .public, allowedGroupIds: [], publicationStatus: .archived, publishedAt: sampleDate, order: 100, audioGuideText: nil)
    ]

    public static let exercises: [String: [Exercise]] = [
        "ex-l1-toan-1": [
            Exercise(id: "q1-1", lessonId: "l1-toan-1", type: .multipleChoice, prompt: "Có 4 quả cam, thêm 3 quả cam nữa. Tất cả có mấy quả cam?", options: ["6 quả cam", "7 quả cam", "8 quả cam", "5 quả cam"], matchingPairs: [], correctAnswer: "7 quả cam", explanation: "Ta lấy 4 + 3 = 7 quả cam.", hint: "Con giữ 4 trong đầu rồi đếm thêm 3: 5, 6, 7.", order: 1, topicTag: "Cộng trong phạm vi 10"),
            Exercise(id: "q1-2", lessonId: "l1-toan-1", type: .trueFalse, prompt: "Phép tính 5 + 4 = 9 là Đúng hay Sai?", options: ["Đúng", "Sai"], matchingPairs: [], correctAnswer: "Đúng", explanation: "5 cộng thêm 4 bằng 9.", hint: "Đếm tiếp từ 5 thêm 4 đơn vị.", order: 2, topicTag: "Kiểm tra phép cộng")
        ],
        "ex-l3-toan-1": [
            Exercise(id: "q3-1", lessonId: "l3-toan-1", type: .multipleChoice, prompt: "Kết quả của phép tính 6 × 7 bằng bao nhiêu?", options: ["36", "42", "48", "49"], matchingPairs: [], correctAnswer: "42", explanation: "6 × 7 = 42.", hint: "6 × 6 = 36, cộng thêm 6 là 42.", order: 1, topicTag: "Bảng nhân 6"),
            Exercise(id: "q3-2", lessonId: "l3-toan-1", type: .trueFalse, prompt: "Muốn gấp số 5 lên 6 lần, ta tính 5 + 6 = 11. Đúng hay Sai?", options: ["Đúng", "Sai"], matchingPairs: [], correctAnswer: "Sai", explanation: "Gấp lên 6 lần phải dùng phép nhân: 5 × 6 = 30.", hint: "Cụm từ 'gấp lên ... lần' dùng phép nhân.", order: 2, topicTag: "Gấp một số lên nhiều lần"),
            Exercise(id: "q3-3", lessonId: "l3-toan-1", type: .matching, prompt: "Ghép phép nhân bảng 6 với kết quả đúng:", options: [], matchingPairs: [
                MatchingPair(id: "p1", left: "6 × 4", right: "24"),
                MatchingPair(id: "p2", left: "6 × 8", right: "48"),
                MatchingPair(id: "p3", left: "6 × 9", right: "54")
            ], correctAnswer: "matched", explanation: "6 × 4 = 24, 6 × 8 = 48 và 6 × 9 = 54.", hint: "6 × 9 kém 60 đúng 6 đơn vị.", order: 3, topicTag: "Ghép cặp bảng nhân 6")
        ]
    ]
}
