import Foundation

/// Illustrative catalog covering Grades 1–6, 3 teachers, outlines, attachments, exercises, and study groups.
enum MockCatalog {
    static let grades: [GradeLevel] = [
        GradeLevel(id: 1, label: "Lớp 1", subtitle: "Làm quen chữ & số"),
        GradeLevel(id: 2, label: "Lớp 2", subtitle: "Tính nhẩm & đọc hiểu"),
        GradeLevel(id: 3, label: "Lớp 3", subtitle: "Bảng nhân chia & tập làm văn"),
        GradeLevel(id: 4, label: "Lớp 4", subtitle: "Phân số & khoa học"),
        GradeLevel(id: 5, label: "Lớp 5", subtitle: "Số thập phân & ôn chuyển cấp"),
        GradeLevel(id: 6, label: "Lớp 6", subtitle: "Số tự nhiên & Ngữ văn")
    ]

    static let subjects: [Subject] = [
        Subject(id: "math", name: "Toán học", shortName: "Toán", gradeIds: [1, 2, 3, 4, 5, 6], sfSymbol: "function", accentHex: "#4F63E6"),
        Subject(id: "vietnamese", name: "Tiếng Việt", shortName: "Tiếng Việt", gradeIds: [1, 2, 3, 4, 5], sfSymbol: "book.closed.fill", accentHex: "#22A99A"),
        Subject(id: "literature", name: "Ngữ văn", shortName: "Ngữ văn", gradeIds: [6], sfSymbol: "text.book.closed.fill", accentHex: "#22A99A"),
        Subject(id: "english", name: "Tiếng Anh", shortName: "Tiếng Anh", gradeIds: [3, 4, 5, 6], sfSymbol: "character.bubble.fill", accentHex: "#E07A5F"),
        Subject(id: "science", name: "Khoa học tự nhiên", shortName: "Khoa học", gradeIds: [4, 5, 6], sfSymbol: "leaf.fill", accentHex: "#2A9D8F")
    ]

    static let teachers: [Teacher] = [
        Teacher(
            id: "teacher-primary",
            name: "Cô Nguyễn Thị Lan",
            title: "Giáo viên Tiểu học — Toán & Tiếng Việt",
            avatarURL: "",
            bio: "Cô Lan chia sẻ các bài giảng ngắn gọn, gần gũi cùng đề cương và phiếu luyện tập minh họa giúp học sinh tự ôn bài nhẹ nhàng tại nhà.",
            subjectIds: ["math", "vietnamese"],
            gradeIds: [1, 2, 3, 4, 5],
            isPrimary: true
        ),
        Teacher(
            id: "teacher-math-science",
            name: "Thầy Trần Quang Minh",
            title: "Giáo viên minh họa — Toán & Khoa học",
            avatarURL: "",
            bio: "Hồ sơ giáo viên minh họa kiểm thử khả năng mở rộng nhiều giáo viên cho lớp 4 đến lớp 6.",
            subjectIds: ["math", "science"],
            gradeIds: [4, 5, 6],
            isPrimary: false
        ),
        Teacher(
            id: "teacher-language-arts",
            name: "Cô Lê Thu Hương",
            title: "Giáo viên minh họa — Tiếng Việt, Ngữ văn & Tiếng Anh",
            avatarURL: "",
            bio: "Hồ sơ giáo viên minh họa chia sẻ bài đọc hiểu, tập làm văn và từ vựng Tiếng Anh cơ bản.",
            subjectIds: ["vietnamese", "literature", "english"],
            gradeIds: [1, 2, 3, 4, 5, 6],
            isPrimary: false
        )
    ]

    static let studyGroups: [StudyGroup] = [
        StudyGroup(
            id: "group-grade3-a",
            inviteCode: "CLASS3A-2026",
            teacherId: "teacher-primary",
            name: "Nhóm Ôn Toán Lớp 3A — Cô Lan",
            gradeId: 3,
            description: "Nhóm ôn tập cuối tuần dành cho học sinh lớp 3A (luồng minh họa).",
            isExpired: false
        ),
        StudyGroup(
            id: "group-grade5-math",
            inviteCode: "MATH5-2026",
            teacherId: "teacher-math-science",
            name: "Nhóm Toán Chuyển Cấp Lớp 5 — Thầy Minh",
            gradeId: 5,
            description: "Nhóm ôn số thập phân và hình học lớp 5 (luồng minh họa).",
            isExpired: false
        ),
        StudyGroup(
            id: "group-expired",
            inviteCode: "EXPIRED-2025",
            teacherId: "teacher-primary",
            name: "Nhóm Hè 2025 — Cô Lan",
            gradeId: 2,
            description: "Mã mời đã hết hiệu lực.",
            isExpired: true
        )
    ]

    static let courses: [Course] = [
        Course(id: "course-g1-math", teacherId: "teacher-primary", title: "Toán lớp 1 — Phép cộng, trừ cơ bản", description: "Làm quen phép cộng trừ trong phạm vi 10.", coverURL: nil, gradeId: 1, subjectId: "math", chapterIds: ["chapter-g1-math-1"]),
        Course(id: "course-g1-vietnamese", teacherId: "teacher-primary", title: "Tiếng Việt lớp 1 — Thanh điệu & ghép vần", description: "Phân biệt 6 thanh điệu và đọc tiếng ngắn.", coverURL: nil, gradeId: 1, subjectId: "vietnamese", chapterIds: ["chapter-g1-vietnamese-1"]),
        Course(id: "course-g2-math", teacherId: "teacher-primary", title: "Toán lớp 2 — Cộng trừ có nhớ", description: "Tách số tròn chục và đặt tính chính xác.", coverURL: nil, gradeId: 2, subjectId: "math", chapterIds: ["chapter-g2-math-1"]),
        Course(id: "course-g2-vietnamese", teacherId: "teacher-language-arts", title: "Tiếng Việt lớp 2 — Đọc hiểu ngắn", description: "Luyện đọc câu chuyện ấm áp và trả lời câu hỏi.", coverURL: nil, gradeId: 2, subjectId: "vietnamese", chapterIds: ["chapter-g2-vietnamese-1"]),
        Course(id: "course-g3-math", teacherId: "teacher-primary", title: "Toán lớp 3 — Bảng nhân & Chu vi", description: "Trọng tâm bảng nhân 6, chu vi hình chữ nhật và phiếu nhóm 3A.", coverURL: nil, gradeId: 3, subjectId: "math", chapterIds: ["chapter-g3-math-1", "chapter-g3-math-2"]),
        Course(id: "course-g4-math", teacherId: "teacher-math-science", title: "Toán lớp 4 — Phân số", description: "Hiểu bản chất và rút gọn phân số tối giản.", coverURL: nil, gradeId: 4, subjectId: "math", chapterIds: ["chapter-g4-math-1"]),
        Course(id: "course-g4-vietnamese", teacherId: "teacher-primary", title: "Tiếng Việt lớp 4 — Văn miêu tả cây cối", description: "Lập dàn ý 3 phần cho bài văn tả cây cối.", coverURL: nil, gradeId: 4, subjectId: "vietnamese", chapterIds: ["chapter-g4-vietnamese-1"]),
        Course(id: "course-g5-math", teacherId: "teacher-math-science", title: "Toán lớp 5 — Số thập phân", description: "Đặt tính cộng trừ số thập phân thẳng dấu phẩy.", coverURL: nil, gradeId: 5, subjectId: "math", chapterIds: ["chapter-g5-math-1"]),
        Course(id: "course-g5-science", teacherId: "teacher-math-science", title: "Khoa học lớp 5 — Vòng tuần hoàn nước", description: "Bay hơi, ngưng tụ và bảo vệ nguồn nước.", coverURL: nil, gradeId: 5, subjectId: "science", chapterIds: ["chapter-g5-science-1"]),
        Course(id: "course-g6-math", teacherId: "teacher-math-science", title: "Toán lớp 6 — Tập hợp số tự nhiên", description: "Cách viết tập hợp, ký hiệu thuộc và không thuộc.", coverURL: nil, gradeId: 6, subjectId: "math", chapterIds: ["chapter-g6-math-1"]),
        Course(id: "course-g6-literature", teacherId: "teacher-language-arts", title: "Ngữ văn lớp 6 — Truyền thuyết Việt Nam", description: "Tìm hiểu truyện Thánh Gióng và đặc trưng truyền thuyết.", coverURL: nil, gradeId: 6, subjectId: "literature", chapterIds: ["chapter-g6-literature-1"])
    ]

    static let chapters: [Chapter] = [
        Chapter(id: "chapter-g1-math-1", courseId: "course-g1-math", title: "Chương 1: Phép cộng trong phạm vi 10", order: 1, lessonIds: ["lesson-g1-math-1"]),
        Chapter(id: "chapter-g1-vietnamese-1", courseId: "course-g1-vietnamese", title: "Chương 1: 6 thanh điệu Tiếng Việt", order: 1, lessonIds: ["lesson-g1-vietnamese-1"]),
        Chapter(id: "chapter-g2-math-1", courseId: "course-g2-math", title: "Chương 1: Phép cộng có nhớ qua 10", order: 1, lessonIds: ["lesson-g2-math-1"]),
        Chapter(id: "chapter-g2-vietnamese-1", courseId: "course-g2-vietnamese", title: "Chương 1: Truyện đọc hiểu", order: 1, lessonIds: ["lesson-g2-vietnamese-1"]),
        Chapter(id: "chapter-g3-math-1", courseId: "course-g3-math", title: "Chương 1: Bảng nhân 6 & Chu vi", order: 1, lessonIds: ["lesson-g3-math-1", "lesson-g3-math-2"]),
        Chapter(id: "chapter-g3-math-2", courseId: "course-g3-math", title: "Chương 2: Ôn tập nhóm 3A", order: 2, lessonIds: ["lesson-g3-math-group"]),
        Chapter(id: "chapter-g4-math-1", courseId: "course-g4-math", title: "Chương 1: Rút gọn phân số", order: 1, lessonIds: ["lesson-g4-math-1"]),
        Chapter(id: "chapter-g4-vietnamese-1", courseId: "course-g4-vietnamese", title: "Chương 1: Dàn ý tả cây cối", order: 1, lessonIds: ["lesson-g4-vietnamese-1"]),
        Chapter(id: "chapter-g5-math-1", courseId: "course-g5-math", title: "Chương 1: Cộng trừ số thập phân", order: 1, lessonIds: ["lesson-g5-math-1"]),
        Chapter(id: "chapter-g5-science-1", courseId: "course-g5-science", title: "Chương 1: Nước trong tự nhiên", order: 1, lessonIds: ["lesson-g5-science-1"]),
        Chapter(id: "chapter-g6-math-1", courseId: "course-g6-math", title: "Chương 1: Tập hợp số tự nhiên", order: 1, lessonIds: ["lesson-g6-math-1"]),
        Chapter(id: "chapter-g6-literature-1", courseId: "course-g6-literature", title: "Chương 1: Truyền thuyết", order: 1, lessonIds: ["lesson-g6-literature-1"])
    ]

    static let outlines: [String: Outline] = [
        "outline-g1-math-1": Outline(
            id: "outline-g1-math-1",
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
        "outline-g3-math-1": Outline(
            id: "outline-g3-math-1",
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
        "outline-g4-vietnamese-1": Outline(
            id: "outline-g4-vietnamese-1",
            title: "Đề cương PDF: Cấu tạo bài văn tả cây cối",
            format: .pdf,
            structuredContent: nil,
            fileURL: "SampleOutline.pdf",
            fileSize: "510 KB",
            allowDownload: true
        ),
        "outline-g6-literature-1": Outline(
            id: "outline-g6-literature-1",
            title: "Đề cương Word: Truyền thuyết Thánh Gióng (.docx)",
            format: .docx,
            structuredContent: nil,
            fileURL: "saint-giong-outline.docx",
            fileSize: "84 KB",
            allowDownload: true
        )
    ]

    private static let sampleDate = Date(timeIntervalSince1970: 1_789_000_000)

    static let lessons: [Lesson] = [
        Lesson(id: "lesson-g1-math-1", courseId: "course-g1-math", chapterId: "chapter-g1-math-1", teacherId: "teacher-primary", gradeId: 1, subjectId: "math", title: "Phép cộng trong phạm vi 10", summary: "Cùng cô Lan đếm hình ảnh để hiểu phép cộng trong phạm vi 10.", objectives: ["Hiểu ý nghĩa phép cộng", "Tính đúng trong phạm vi 10"], thumbnailURL: nil, youtubeVideoId: nil, youtubeUnavailableNote: "Video bài giảng minh họa chưa gắn liên kết YouTube thật.", outlineId: "outline-g1-math-1", attachments: [Attachment(id: "attachment-g1-math-1", title: "Phiếu tập đếm lớp 1 (PDF)", fileURL: "SampleOutline.pdf", mimeType: "application/pdf", fileSize: "310 KB", allowDownload: true, isBrokenDemo: false)], exerciseSetId: "exercise-g1-math-1", visibility: .public, allowedGroupIds: [], publicationStatus: .published, publishedAt: sampleDate, order: 1, audioGuideText: "Chào con! Hôm nay cô Lan hướng dẫn bài Phép cộng trong phạm vi 10."),
        Lesson(id: "lesson-g1-vietnamese-1", courseId: "course-g1-vietnamese", chapterId: "chapter-g1-vietnamese-1", teacherId: "teacher-primary", gradeId: 1, subjectId: "vietnamese", title: "Nhận biết 6 thanh điệu Tiếng Việt", summary: "Phân biệt thanh ngang, huyền, sắc, hỏi, ngã, nặng qua từ gần gũi.", objectives: ["Đọc đúng 6 thanh điệu"], thumbnailURL: nil, youtubeVideoId: nil, youtubeUnavailableNote: "Video minh họa chưa liên kết YouTube.", outlineId: nil, attachments: [], exerciseSetId: "exercise-g1-math-1", visibility: .public, allowedGroupIds: [], publicationStatus: .published, publishedAt: sampleDate, order: 1, audioGuideText: "Con hãy luyện đọc 6 thanh điệu cùng cô nhé."),
        Lesson(id: "lesson-g2-math-1", courseId: "course-g2-math", chapterId: "chapter-g2-math-1", teacherId: "teacher-primary", gradeId: 2, subjectId: "math", title: "Phép cộng có nhớ qua 10", summary: "Tách số để cộng tròn chục thật nhanh.", objectives: ["Biết tách số tròn chục", "Tính đúng phép cộng có nhớ"], thumbnailURL: nil, youtubeVideoId: nil, youtubeUnavailableNote: "Video minh họa chưa liên kết YouTube.", outlineId: nil, attachments: [], exerciseSetId: "exercise-g1-math-1", visibility: .public, allowedGroupIds: [], publicationStatus: .published, publishedAt: sampleDate, order: 1, audioGuideText: "Hôm nay con học phép cộng có nhớ qua 10."),
        Lesson(id: "lesson-g2-vietnamese-1", courseId: "course-g2-vietnamese", chapterId: "chapter-g2-vietnamese-1", teacherId: "teacher-language-arts", gradeId: 2, subjectId: "vietnamese", title: "Đọc hiểu: Bông hoa cúc trắng (Không có bài tập)", summary: "Bài đọc hiểu minh họa trạng thái chưa có bộ câu hỏi luyện tập.", objectives: ["Đọc trơn ngắt nghỉ đúng dấu câu"], thumbnailURL: nil, youtubeVideoId: nil, youtubeUnavailableNote: nil, outlineId: nil, attachments: [Attachment(id: "attachment-g2-vietnamese-1", title: "Bản đọc truyện (Chỉ xem trực tuyến)", fileURL: "SampleOutline.pdf", mimeType: "application/pdf", fileSize: "280 KB", allowDownload: false, isBrokenDemo: false)], exerciseSetId: nil, visibility: .public, allowedGroupIds: [], publicationStatus: .published, publishedAt: sampleDate, order: 1, audioGuideText: nil),
        Lesson(id: "lesson-g3-math-1", courseId: "course-g3-math", chapterId: "chapter-g3-math-1", teacherId: "teacher-primary", gradeId: 3, subjectId: "math", title: "Bảng nhân 6 và bài toán gấp một số lên nhiều lần", summary: "Bài học mẫu đầy đủ đề cương, PDF tải offline và đủ cả 3 dạng luyện tập.", objectives: ["Thuộc bảng nhân 6", "Giải toán gấp một số lên nhiều lần"], thumbnailURL: nil, youtubeVideoId: "M7lc1UVf-VE", youtubeUnavailableNote: nil, outlineId: "outline-g3-math-1", attachments: [Attachment(id: "attachment-g3-math-1", title: "Bảng nhân 6 & Phiếu ôn tập (PDF)", fileURL: "SampleOutline.pdf", mimeType: "application/pdf", fileSize: "390 KB", allowDownload: true, isBrokenDemo: false)], exerciseSetId: "exercise-g3-math-1", visibility: .public, allowedGroupIds: [], publicationStatus: .published, publishedAt: sampleDate, order: 1, audioGuideText: nil),
        Lesson(id: "lesson-g3-math-2", courseId: "course-g3-math", chapterId: "chapter-g3-math-1", teacherId: "teacher-primary", gradeId: 3, subjectId: "math", title: "Chu vi hình chữ nhật và hình vuông", summary: "Áp dụng công thức P = (a + b) × 2 và P = a × 4.", objectives: ["Tính đúng chu vi hai hình cơ bản"], thumbnailURL: nil, youtubeVideoId: nil, youtubeUnavailableNote: "Video này minh họa trạng thái video không cho phép nhúng hoặc đã bị gỡ.", outlineId: "outline-g3-math-1", attachments: [], exerciseSetId: "exercise-g3-math-1", visibility: .public, allowedGroupIds: [], publicationStatus: .published, publishedAt: sampleDate, order: 2, audioGuideText: nil),
        Lesson(id: "lesson-g3-math-group", courseId: "course-g3-math", chapterId: "chapter-g3-math-2", teacherId: "teacher-primary", gradeId: 3, subjectId: "math", title: "Phiếu ôn cuối tuần — Nhóm 3A (Nội dung riêng)", summary: "Chỉ hiển thị khi học sinh đã tham gia nhóm Ôn Toán Lớp 3A (mã CLASS3A-2026).", objectives: ["Ôn tổng hợp bảng nhân 6"], thumbnailURL: nil, youtubeVideoId: nil, youtubeUnavailableNote: nil, outlineId: "outline-g4-vietnamese-1", attachments: [], exerciseSetId: "exercise-g3-math-1", visibility: .groupOnly, allowedGroupIds: ["group-grade3-a"], publicationStatus: .published, publishedAt: sampleDate, order: 3, audioGuideText: nil),
        Lesson(id: "lesson-g4-math-1", courseId: "course-g4-math", chapterId: "chapter-g4-math-1", teacherId: "teacher-math-science", gradeId: 4, subjectId: "math", title: "Rút gọn phân số về phân số tối giản", summary: "Chia cả tử số và mẫu số cho cùng một số tự nhiên lớn hơn 1.", objectives: ["Rút gọn phân số chính xác"], thumbnailURL: nil, youtubeVideoId: nil, youtubeUnavailableNote: "Video minh họa chưa liên kết YouTube.", outlineId: "outline-g3-math-1", attachments: [], exerciseSetId: "exercise-g3-math-1", visibility: .public, allowedGroupIds: [], publicationStatus: .published, publishedAt: sampleDate, order: 1, audioGuideText: nil),
        Lesson(id: "lesson-g4-vietnamese-1", courseId: "course-g4-vietnamese", chapterId: "chapter-g4-vietnamese-1", teacherId: "teacher-primary", gradeId: 4, subjectId: "vietnamese", title: "Cấu tạo bài văn tả cây cối (Chỉ PDF)", summary: "Bài giảng chỉ gồm tài liệu PDF có thể phóng to và tải đọc offline.", objectives: ["Nắm bố cục 3 phần bài văn tả cây cối"], thumbnailURL: nil, youtubeVideoId: nil, youtubeUnavailableNote: nil, outlineId: "outline-g4-vietnamese-1", attachments: [Attachment(id: "attachment-g4-vietnamese-pdf", title: "Đề cương tả cây cối (PDF)", fileURL: "SampleOutline.pdf", mimeType: "application/pdf", fileSize: "510 KB", allowDownload: true, isBrokenDemo: false)], exerciseSetId: nil, visibility: .public, allowedGroupIds: [], publicationStatus: .published, publishedAt: sampleDate, order: 1, audioGuideText: nil),
        Lesson(id: "lesson-g5-math-1", courseId: "course-g5-math", chapterId: "chapter-g5-math-1", teacherId: "teacher-math-science", gradeId: 5, subjectId: "math", title: "Cộng và trừ số thập phân", summary: "Đặt dấu phẩy thẳng cột và kiểm tra xử lý lỗi tệp hỏng.", objectives: ["Cộng trừ số thập phân không nhầm hàng"], thumbnailURL: nil, youtubeVideoId: nil, youtubeUnavailableNote: "Video minh họa chưa liên kết YouTube.", outlineId: "outline-g3-math-1", attachments: [Attachment(id: "attachment-g5-broken", title: "Tệp lỗi minh họa (Kiểm tra lỗi PDF)", fileURL: "broken.pdf", mimeType: "application/pdf", fileSize: "120 KB", allowDownload: true, isBrokenDemo: true)], exerciseSetId: "exercise-g3-math-1", visibility: .public, allowedGroupIds: [], publicationStatus: .published, publishedAt: sampleDate, order: 1, audioGuideText: nil),
        Lesson(id: "lesson-g5-science-1", courseId: "course-g5-science", chapterId: "chapter-g5-science-1", teacherId: "teacher-math-science", gradeId: 5, subjectId: "science", title: "Vòng tuần hoàn của nước", summary: "Bay hơi, ngưng tụ tạo mây và mưa rơi.", objectives: ["Mô tả vòng tuần hoàn nước"], thumbnailURL: nil, youtubeVideoId: nil, youtubeUnavailableNote: nil, outlineId: "outline-g3-math-1", attachments: [], exerciseSetId: "exercise-g3-math-1", visibility: .public, allowedGroupIds: [], publicationStatus: .published, publishedAt: sampleDate, order: 1, audioGuideText: nil),
        Lesson(id: "lesson-g6-math-1", courseId: "course-g6-math", chapterId: "chapter-g6-math-1", teacherId: "teacher-math-science", gradeId: 6, subjectId: "math", title: "Tập hợp và phần tử của tập hợp số tự nhiên", summary: "Liệt kê phần tử và dùng ký hiệu thuộc (∈), không thuộc (∉).", objectives: ["Phân biệt tập hợp N và N*"], thumbnailURL: nil, youtubeVideoId: nil, youtubeUnavailableNote: "Video minh họa chưa liên kết YouTube.", outlineId: "outline-g3-math-1", attachments: [], exerciseSetId: "exercise-g3-math-1", visibility: .public, allowedGroupIds: [], publicationStatus: .published, publishedAt: sampleDate, order: 1, audioGuideText: nil),
        Lesson(id: "lesson-g6-literature-1", courseId: "course-g6-literature", chapterId: "chapter-g6-literature-1", teacherId: "teacher-language-arts", gradeId: 6, subjectId: "literature", title: "Truyền thuyết Thánh Gióng (Đề cương Word)", summary: "Minh họa xử lý tài liệu .docx chưa hỗ trợ xem trực tiếp.", objectives: ["Hiểu ý nghĩa chi tiết kỳ ảo"], thumbnailURL: nil, youtubeVideoId: nil, youtubeUnavailableNote: nil, outlineId: "outline-g6-literature-1", attachments: [Attachment(id: "attachment-g6-literature-docx", title: "Phiếu soạn bài Thánh Gióng (.docx)", fileURL: "saint-giong-outline.docx", mimeType: "application/vnd.openxmlformats-officedocument.wordprocessingml.document", fileSize: "84 KB", allowDownload: true, isBrokenDemo: false)], exerciseSetId: "exercise-g3-math-1", visibility: .public, allowedGroupIds: [], publicationStatus: .published, publishedAt: sampleDate, order: 1, audioGuideText: nil),
        Lesson(id: "lesson-g3-draft", courseId: "course-g3-math", chapterId: "chapter-g3-math-1", teacherId: "teacher-primary", gradeId: 3, subjectId: "math", title: "[Draft] Bảng chia 6", summary: "Bản nháp không hiển thị.", objectives: [], thumbnailURL: nil, youtubeVideoId: nil, youtubeUnavailableNote: nil, outlineId: nil, attachments: [], exerciseSetId: nil, visibility: .public, allowedGroupIds: [], publicationStatus: .draft, publishedAt: sampleDate, order: 99, audioGuideText: nil),
        Lesson(id: "lesson-g3-archived", courseId: "course-g3-math", chapterId: "chapter-g3-math-1", teacherId: "teacher-primary", gradeId: 3, subjectId: "math", title: "Phiếu ôn cũ (Đã gỡ)", summary: "Bài đã ngừng xuất bản.", objectives: [], thumbnailURL: nil, youtubeVideoId: nil, youtubeUnavailableNote: nil, outlineId: nil, attachments: [], exerciseSetId: nil, visibility: .public, allowedGroupIds: [], publicationStatus: .archived, publishedAt: sampleDate, order: 100, audioGuideText: nil)
    ]

    static let exercises: [String: [Exercise]] = [
        "exercise-g1-math-1": [
            Exercise(id: "question-g1-1", lessonId: "lesson-g1-math-1", type: .multipleChoice, prompt: "Có 4 quả cam, thêm 3 quả cam nữa. Tất cả có mấy quả cam?", options: ["6 quả cam", "7 quả cam", "8 quả cam", "5 quả cam"], matchingPairs: [], correctAnswer: "7 quả cam", explanation: "Ta lấy 4 + 3 = 7 quả cam.", hint: "Con giữ 4 trong đầu rồi đếm thêm 3: 5, 6, 7.", order: 1, topicTag: "Cộng trong phạm vi 10"),
            Exercise(id: "question-g1-2", lessonId: "lesson-g1-math-1", type: .trueFalse, prompt: "Phép tính 5 + 4 = 9 là Đúng hay Sai?", options: ["Đúng", "Sai"], matchingPairs: [], correctAnswer: "Đúng", explanation: "5 cộng thêm 4 bằng 9.", hint: "Đếm tiếp từ 5 thêm 4 đơn vị.", order: 2, topicTag: "Kiểm tra phép cộng")
        ],
        "exercise-g3-math-1": [
            Exercise(id: "question-g3-1", lessonId: "lesson-g3-math-1", type: .multipleChoice, prompt: "Kết quả của phép tính 6 × 7 bằng bao nhiêu?", options: ["36", "42", "48", "49"], matchingPairs: [], correctAnswer: "42", explanation: "6 × 7 = 42.", hint: "6 × 6 = 36, cộng thêm 6 là 42.", order: 1, topicTag: "Bảng nhân 6"),
            Exercise(id: "question-g3-2", lessonId: "lesson-g3-math-1", type: .trueFalse, prompt: "Muốn gấp số 5 lên 6 lần, ta tính 5 + 6 = 11. Đúng hay Sai?", options: ["Đúng", "Sai"], matchingPairs: [], correctAnswer: "Sai", explanation: "Gấp lên 6 lần phải dùng phép nhân: 5 × 6 = 30.", hint: "Cụm từ 'gấp lên ... lần' dùng phép nhân.", order: 2, topicTag: "Gấp một số lên nhiều lần"),
            Exercise(id: "question-g3-3", lessonId: "lesson-g3-math-1", type: .matching, prompt: "Ghép phép nhân bảng 6 với kết quả đúng:", options: [], matchingPairs: [
                MatchingPair(id: "pair-1", left: "6 × 4", right: "24"),
                MatchingPair(id: "pair-2", left: "6 × 8", right: "48"),
                MatchingPair(id: "pair-3", left: "6 × 9", right: "54")
            ], correctAnswer: "matched", explanation: "6 × 4 = 24, 6 × 8 = 48 và 6 × 9 = 54.", hint: "6 × 9 kém 60 đúng 6 đơn vị.", order: 3, topicTag: "Ghép cặp bảng nhân 6")
        ]
    ]

    static func teacherName(for teacherId: String) -> String {
        teachers.first(where: { $0.id == teacherId })?.name ?? ""
    }

    static func subjectShortName(for subjectId: String) -> String {
        subjects.first(where: { $0.id == subjectId })?.shortName ?? ""
    }
}
