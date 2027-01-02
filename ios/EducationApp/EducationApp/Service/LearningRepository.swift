import Foundation

/// Giao thức cung cấp dữ liệu bài giảng giúp dễ chuyển đổi giữa dữ liệu mẫu và API thật.
protocol LearningRepository {
    func loadCatalog() async throws -> LearningCatalog
}

/// Kho dữ liệu mẫu đồng bộ hoàn toàn với bản web Stitch (Lớp 1–6, trọng tâm Lớp 4 — Toán 5 bài).
struct MockLearningRepository: LearningRepository {
    func loadCatalog() async throws -> LearningCatalog {
        Self.makeSampleCatalog()
    }

    /// Tạo dữ liệu mẫu đồng bộ (có thể gọi trực tiếp trong khởi tạo `LearningStore` hoặc Unit Test).
    static func makeSampleCatalog() -> LearningCatalog {
        let grades = (1...6).map { Grade(id: $0, label: "Lớp \($0)") }

        let subjects: [Subject] = [
            Subject(id: "math", name: "Toán học", shortName: "Toán", gradeIds: Array(1...6)),
            Subject(id: "vietnamese", name: "Tiếng Việt", shortName: "Tiếng Việt", gradeIds: Array(1...6)),
            Subject(id: "science", name: "Khoa học", shortName: "Khoa học", gradeIds: Array(1...6)),
            Subject(id: "writing", name: "Tập viết", shortName: "Tập viết", gradeIds: Array(1...6))
        ]

        let teachers: [Teacher] = [
            Teacher(
                id: "teacher-minh-anh",
                name: "Cô Minh Anh",
                bio: "Giáo viên Toán tiểu học — nội dung mẫu minh họa.",
                subjectIds: ["math"],
                gradeIds: Array(1...6)
            ),
            Teacher(
                id: "teacher-lan-huong",
                name: "Cô Lan Hương",
                bio: "Giáo viên Tiếng Việt — nội dung mẫu minh họa.",
                subjectIds: ["vietnamese", "writing"],
                gradeIds: Array(1...6)
            ),
            Teacher(
                id: "teacher-thu-ha",
                name: "Cô Thu Hà",
                bio: "Giáo viên Khoa học tự nhiên — nội dung mẫu minh họa.",
                subjectIds: ["science"],
                gradeIds: Array(1...6)
            )
        ]

        let courses: [Course] = [
            Course(
                id: "course-math-4",
                teacherId: "teacher-minh-anh",
                subjectId: "math",
                gradeId: 4,
                title: "Phân số & So sánh phân số",
                description: "Hiểu bản chất phân số qua hình ảnh băng giấy, cách rút gọn và so sánh dễ nhớ."
            ),
            Course(
                id: "course-viet-4",
                teacherId: "teacher-lan-huong",
                subjectId: "vietnamese",
                gradeId: 4,
                title: "Đọc hiểu & Tập làm văn",
                description: "Luyện đọc tìm ý chính và viết đoạn văn miêu tả cây cối gần gũi."
            ),
            Course(
                id: "course-sci-4",
                teacherId: "teacher-thu-ha",
                subjectId: "science",
                gradeId: 4,
                title: "Khám phá tự nhiên quanh em",
                description: "Tìm hiểu vòng tuần hoàn của nước, không khí và ánh sáng."
            ),
            Course(
                id: "course-math-1",
                teacherId: "teacher-minh-anh",
                subjectId: "math",
                gradeId: 1,
                title: "Làm quen các số trong phạm vi 10",
                description: "Đếm số, so sánh nhiều hơn — ít hơn và phép cộng trừ đầu tiên."
            ),
            Course(
                id: "course-math-2",
                teacherId: "teacher-minh-anh",
                subjectId: "math",
                gradeId: 2,
                title: "Phép cộng trừ có nhớ",
                description: "Ôn bảng cộng trừ qua 10 và giải toán có lời văn một bước."
            ),
            Course(
                id: "course-math-3",
                teacherId: "teacher-minh-anh",
                subjectId: "math",
                gradeId: 3,
                title: "Bảng nhân chia & Chu vi",
                description: "Ghi nhớ bảng nhân 6–9 và tính chu vi hình chữ nhật, hình vuông."
            ),
            Course(
                id: "course-math-5",
                teacherId: "teacher-minh-anh",
                subjectId: "math",
                gradeId: 5,
                title: "Số thập phân & Tỉ số phần trăm",
                description: "Đọc viết số thập phân và áp dụng vào bài toán thực tế."
            ),
            Course(
                id: "course-math-6",
                teacherId: "teacher-minh-anh",
                subjectId: "math",
                gradeId: 6,
                title: "Số tự nhiên & Tính chia hết",
                description: "Ước, bội, dấu hiệu chia hết và nền tảng chuyển cấp."
            )
        ]

        let chapters: [Chapter] = [
            Chapter(id: "ch-m4-1", courseId: "course-math-4", order: 1, title: "Làm quen với phân số"),
            Chapter(id: "ch-m4-2", courseId: "course-math-4", order: 2, title: "Rút gọn & So sánh"),
            Chapter(id: "ch-v4-1", courseId: "course-viet-4", order: 1, title: "Tả cây cối"),
            Chapter(id: "ch-s4-1", courseId: "course-sci-4", order: 1, title: "Nước trong thiên nhiên"),
            Chapter(id: "ch-m1-1", courseId: "course-math-1", order: 1, title: "Các số từ 0 đến 10"),
            Chapter(id: "ch-m2-1", courseId: "course-math-2", order: 1, title: "Phép tính qua 10"),
            Chapter(id: "ch-m3-1", courseId: "course-math-3", order: 1, title: "Bảng nhân chia"),
            Chapter(id: "ch-m5-1", courseId: "course-math-5", order: 1, title: "Khái niệm số thập phân"),
            Chapter(id: "ch-m6-1", courseId: "course-math-6", order: 1, title: "Quan hệ chia hết")
        ]

        let outlines: [String: Outline] = [
            "out-m4-3": Outline(
                id: "out-m4-3",
                title: "Đề cương: Phân số bằng nhau",
                format: .structured,
                sections: [
                    OutlineSection(
                        heading: "Quan sát hai băng giấy chia phần bằng nhau",
                        bullets: [
                            "Băng giấy thứ nhất chia 2 phần, tô màu 1 phần → phân số 1/2.",
                            "Băng giấy thứ hai chia 4 phần, tô màu 2 phần → phân số 2/4."
                        ],
                        example: nil
                    ),
                    OutlineSection(
                        heading: "Tính chất cơ bản của phân số (nhân và chia)",
                        bullets: [
                            "Nhân cả tử và mẫu với cùng một số tự nhiên khác 0.",
                            "Chia cả tử và mẫu cho cùng một số tự nhiên lớn hơn 1 mà cả hai đều chia hết."
                        ],
                        example: "1/2 = (1 × 2) / (2 × 2) = 2/4"
                    ),
                    OutlineSection(
                        heading: "Ví dụ tìm phân số bằng nhau và bài tập tự luyện",
                        bullets: ["Làm bài 1–3 trong phiếu bài tập phân số.pdf đính kèm."],
                        example: nil
                    )
                ],
                pdfPages: [],
                fileSize: nil,
                allowDownload: false
            ),
            "out-m4-4": Outline(
                id: "out-m4-4",
                title: "Đề cương PDF: Rút gọn phân số",
                format: .pdf,
                sections: [],
                pdfPages: [
                    PDFPageContent(
                        pageNumber: 1,
                        heading: "Các bước rút gọn phân số",
                        paragraphs: [
                            "Bước 1: Xét xem tử số và mẫu số cùng chia hết cho số tự nhiên nào lớn hơn 1.",
                            "Bước 2: Chia tử số và mẫu số cho số đó và lặp lại tới khi phân số tối giản."
                        ],
                        callout: "Ví dụ: 6/8 = (6 : 2) / (8 : 2) = 3/4"
                    )
                ],
                fileSize: "420 KB",
                allowDownload: true
            )
        ]

        let lessons: [Lesson] = [
            // Lớp 4 — Toán học (5 bài đúng chuẩn Stitch)
            Lesson(
                id: "les-m4-1",
                courseId: "course-math-4",
                chapterId: "ch-m4-1",
                teacherId: "teacher-minh-anh",
                gradeId: 4,
                subjectId: "math",
                order: 1,
                title: "Khái niệm phân số",
                summary: "Phân số dùng để chỉ một hay nhiều phần bằng nhau được lấy ra từ một đơn vị trọn vẹn.",
                detailParagraph: "Số viết ở trên dấu gạch ngang gọi là tử số, số viết ở dưới dấu gạch ngang gọi là mẫu số (luôn khác 0).",
                keyTakeaway: "Mẫu số luôn phải khác 0 vì không thể chia một vật thành 0 phần.",
                durationLabel: "8 phút",
                youtubeVideoId: nil,
                youtubeStatus: .notLinked,
                youtubeNote: "Bản demo chưa gắn mã video YouTube thật.",
                outlineId: "out-m4-3",
                attachments: [],
                exercises: [],
                visibility: .isPublic,
                publicationStatus: .published,
                allowedGroupIds: []
            ),
            Lesson(
                id: "les-m4-2",
                courseId: "course-math-4",
                chapterId: "ch-m4-1",
                teacherId: "teacher-minh-anh",
                gradeId: 4,
                subjectId: "math",
                order: 2,
                title: "Phân số và phép chia",
                summary: "Thương của phép chia số tự nhiên cho số tự nhiên khác 0 có thể viết thành một phân số.",
                detailParagraph: "Ví dụ: 3 chia 4 viết thành phân số 3/4, trong đó 3 là tử số và 4 là mẫu số.",
                keyTakeaway: "Mọi số tự nhiên đều viết được dưới dạng phân số có mẫu số là 1.",
                durationLabel: "6 phút",
                youtubeVideoId: nil,
                youtubeStatus: .none,
                youtubeNote: nil,
                outlineId: nil,
                attachments: [],
                exercises: [],
                visibility: .isPublic,
                publicationStatus: .published,
                allowedGroupIds: []
            ),
            Lesson(
                id: "les-m4-3",
                courseId: "course-math-4",
                chapterId: "ch-m4-1",
                teacherId: "teacher-minh-anh",
                gradeId: 4,
                subjectId: "math",
                order: 3,
                title: "Phân số bằng nhau",
                summary: "Hãy tưởng tượng mình có hai băng giấy dài bằng nhau. Băng thứ nhất chia làm 2 phần bằng nhau và tô màu 1 phần. Băng thứ hai chia làm 4 phần bằng nhau và tô màu 2 phần.",
                detailParagraph: "Phần được tô màu ở cả hai băng giấy có độ dài bằng nhau. Vì vậy, ta nói phân số 1/2 bằng phân số 2/4.",
                keyTakeaway: "Nếu nhân cả tử số và mẫu số của một phân số với cùng một số tự nhiên khác 0, ta được một phân số mới bằng phân số đã cho.",
                durationLabel: "10 phút",
                youtubeVideoId: nil,
                youtubeStatus: .notLinked,
                youtubeNote: "Chưa gắn videoId hợp lệ — không tự bịa mã video giả.",
                outlineId: "out-m4-3",
                attachments: [
                    Attachment(
                        id: "att-m4-3-pdf",
                        title: "Phiếu bài tập phân số.pdf",
                        mimeType: "application/pdf",
                        fileSize: "420 KB",
                        allowDownload: true,
                        pages: [
                            PDFPageContent(
                                pageNumber: 1,
                                heading: "Phiếu luyện tập: Phân số bằng nhau",
                                paragraphs: [
                                    "Bài 1: Viết 3 phân số bằng với 1/3.",
                                    "Bài 2: Điền số thích hợp vào ô trống để có hai phân số bằng nhau: 2/5 = .../10."
                                ],
                                callout: "Gợi ý: Nhân cả tử và mẫu với cùng một số tự nhiên khác 0."
                            )
                        ]
                    )
                ],
                exercises: [
                    Exercise(
                        id: "ex-m4-3-1",
                        question: "Phân số nào dưới đây bằng với phân số 2/3?",
                        options: ["3/4", "4/6", "4/5", "2/6"],
                        correctIndex: 1,
                        explanation: "Nhân cả tử số và mẫu số của 2/3 với 2 ta được 4/6."
                    )
                ],
                visibility: .isPublic,
                publicationStatus: .published,
                allowedGroupIds: []
            ),
            Lesson(
                id: "les-m4-4",
                courseId: "course-math-4",
                chapterId: "ch-m4-2",
                teacherId: "teacher-minh-anh",
                gradeId: 4,
                subjectId: "math",
                order: 4,
                title: "Rút gọn phân số",
                summary: "Rút gọn phân số là tìm một phân số mới bằng phân số đã cho nhưng có tử số và mẫu số bé hơn.",
                detailParagraph: "Ta chia cả tử số và mẫu số cho cùng một số tự nhiên lớn hơn 1 cho đến khi không chia được nữa.",
                keyTakeaway: "Phân số tối giản là phân số có tử và mẫu không cùng chia hết cho số nào lớn hơn 1.",
                durationLabel: "9 phút",
                youtubeVideoId: nil,
                youtubeStatus: .notLinked,
                youtubeNote: nil,
                outlineId: "out-m4-4",
                attachments: [],
                exercises: [
                    Exercise(
                        id: "ex-m4-4-1",
                        question: "Rút gọn phân số 6/9 ta được:",
                        options: ["2/3", "3/2", "1/3", "6/3"],
                        correctIndex: 0,
                        explanation: "Chia cả tử số và mẫu số của 6/9 cho 3 ta được 2/3."
                    )
                ],
                visibility: .isPublic,
                publicationStatus: .published,
                allowedGroupIds: []
            ),
            Lesson(
                id: "les-m4-5",
                courseId: "course-math-4",
                chapterId: "ch-m4-2",
                teacherId: "teacher-minh-anh",
                gradeId: 4,
                subjectId: "math",
                order: 5,
                title: "Ôn tập & Luyện tập",
                summary: "Cùng ôn lại cách đọc, viết, rút gọn và nhận biết các phân số bằng nhau.",
                detailParagraph: "Hãy chuyển sang mục Luyện tập ở phía trên để thử sức ngay nhé.",
                keyTakeaway: nil,
                durationLabel: "6 câu",
                youtubeVideoId: nil,
                youtubeStatus: .none,
                youtubeNote: nil,
                outlineId: nil,
                attachments: [],
                exercises: [
                    Exercise(
                        id: "ex-m4-5-1",
                        question: "Phân số 5/10 rút gọn thành phân số tối giản là:",
                        options: ["1/2", "2/5", "1/5", "5/2"],
                        correctIndex: 0,
                        explanation: "Chia cả tử và mẫu cho 5: 5 : 5 = 1 và 10 : 5 = 2."
                    )
                ],
                visibility: .isPublic,
                publicationStatus: .published,
                allowedGroupIds: []
            ),

            // Lớp 4 — Tiếng Việt & Khoa học
            Lesson(
                id: "les-v4-1",
                courseId: "course-viet-4",
                chapterId: "ch-v4-1",
                teacherId: "teacher-lan-huong",
                gradeId: 4,
                subjectId: "vietnamese",
                order: 1,
                title: "Tả cây bàng sân trường",
                summary: "Học cách quan sát tán lá, thân cây và bóng mát để viết đoạn văn tả cây bàng sinh động.",
                detailParagraph: "Mùa xuân lá bàng xanh non, mùa hè tán bàng tỏa bóng mát, mùa thu lá chuyển đỏ vàng rất đẹp.",
                keyTakeaway: nil,
                durationLabel: "6 phút",
                youtubeVideoId: nil,
                youtubeStatus: .none,
                youtubeNote: nil,
                outlineId: nil,
                attachments: [],
                exercises: [],
                visibility: .isPublic,
                publicationStatus: .published,
                allowedGroupIds: []
            ),
            Lesson(
                id: "les-s4-1",
                courseId: "course-sci-4",
                chapterId: "ch-s4-1",
                teacherId: "teacher-thu-ha",
                gradeId: 4,
                subjectId: "science",
                order: 1,
                title: "Vòng tuần hoàn của nước",
                summary: "Nước bay hơi tạo thành mây, ngưng tụ rơi xuống thành mưa rồi lại chảy về sông biển.",
                detailParagraph: "Đây là vòng tuần hoàn liên tục giúp duy trì sự sống trên Trái Đất.",
                keyTakeaway: nil,
                durationLabel: "7 phút",
                youtubeVideoId: nil,
                youtubeStatus: .notLinked,
                youtubeNote: nil,
                outlineId: nil,
                attachments: [],
                exercises: [],
                visibility: .isPublic,
                publicationStatus: .published,
                allowedGroupIds: []
            ),

            // Dữ liệu rút gọn cho Lớp 1, 2, 3, 5, 6
            Lesson(
                id: "les-m1-1",
                courseId: "course-math-1",
                chapterId: "ch-m1-1",
                teacherId: "teacher-minh-anh",
                gradeId: 1,
                subjectId: "math",
                order: 1,
                title: "Đếm và viết số từ 1 đến 5",
                summary: "Quan sát nhóm đồ vật quanh em để đếm đúng và nhận mặt các số từ 1 đến 5.",
                detailParagraph: nil,
                keyTakeaway: nil,
                durationLabel: "6 phút",
                youtubeVideoId: nil,
                youtubeStatus: .notLinked,
                youtubeNote: nil,
                outlineId: nil,
                attachments: [],
                exercises: [],
                visibility: .isPublic,
                publicationStatus: .published,
                allowedGroupIds: []
            ),
            Lesson(
                id: "les-m2-1",
                courseId: "course-math-2",
                chapterId: "ch-m2-1",
                teacherId: "teacher-minh-anh",
                gradeId: 2,
                subjectId: "math",
                order: 1,
                title: "Phép cộng qua 10 trong phạm vi 20",
                summary: "Dùng cách tách số để tính nhanh 8 + 5, 9 + 4 thật dễ nhớ.",
                detailParagraph: nil,
                keyTakeaway: nil,
                durationLabel: "7 phút",
                youtubeVideoId: nil,
                youtubeStatus: .notLinked,
                youtubeNote: nil,
                outlineId: nil,
                attachments: [],
                exercises: [],
                visibility: .isPublic,
                publicationStatus: .published,
                allowedGroupIds: []
            ),
            Lesson(
                id: "les-m3-1",
                courseId: "course-math-3",
                chapterId: "ch-m3-1",
                teacherId: "teacher-minh-anh",
                gradeId: 3,
                subjectId: "math",
                order: 1,
                title: "Bảng nhân 6 dễ nhớ",
                summary: "Mẹo cộng thêm 6 và các ví dụ thực tế để thuộc nhanh bảng nhân 6.",
                detailParagraph: nil,
                keyTakeaway: nil,
                durationLabel: "8 phút",
                youtubeVideoId: nil,
                youtubeStatus: .notLinked,
                youtubeNote: nil,
                outlineId: nil,
                attachments: [],
                exercises: [
                    Exercise(
                        id: "ex-m3-1-1",
                        question: "Kết quả của 6 × 7 là:",
                        options: ["36", "42", "48", "40"],
                        correctIndex: 1,
                        explanation: "6 × 6 = 36, cộng thêm 6 nữa bằng 42."
                    )
                ],
                visibility: .isPublic,
                publicationStatus: .published,
                allowedGroupIds: []
            ),
            Lesson(
                id: "les-m5-1",
                courseId: "course-math-5",
                chapterId: "ch-m5-1",
                teacherId: "teacher-minh-anh",
                gradeId: 5,
                subjectId: "math",
                order: 1,
                title: "Làm quen với số thập phân",
                summary: "Cách đọc phần nguyên, dấu phẩy và phần thập phân từ phân số thập phân.",
                detailParagraph: nil,
                keyTakeaway: nil,
                durationLabel: "10 phút",
                youtubeVideoId: nil,
                youtubeStatus: .notLinked,
                youtubeNote: nil,
                outlineId: nil,
                attachments: [],
                exercises: [],
                visibility: .isPublic,
                publicationStatus: .published,
                allowedGroupIds: []
            ),
            Lesson(
                id: "les-m6-1",
                courseId: "course-math-6",
                chapterId: "ch-m6-1",
                teacherId: "teacher-minh-anh",
                gradeId: 6,
                subjectId: "math",
                order: 1,
                title: "Dấu hiệu chia hết cho 2, 3, 5, 9",
                summary: "Ôn tập nhanh cách nhận biết số chia hết qua chữ số tận cùng và tổng các chữ số.",
                detailParagraph: nil,
                keyTakeaway: nil,
                durationLabel: "11 phút",
                youtubeVideoId: nil,
                youtubeStatus: .notLinked,
                youtubeNote: nil,
                outlineId: nil,
                attachments: [],
                exercises: [],
                visibility: .isPublic,
                publicationStatus: .published,
                allowedGroupIds: []
            )
        ]

        return LearningCatalog(
            grades: grades,
            subjects: subjects,
            teachers: teachers,
            courses: courses,
            chapters: chapters,
            outlines: outlines,
            lessons: lessons
        )
    }
}

/// Mẫu kết nối API thật qua `URLSession` + `async/await` cho giai đoạn tiếp theo.
/// Đề cương và danh mục có thể trả về đúng cấu trúc JSON của `LearningCatalog`.
struct RemoteLearningRepository: LearningRepository {
    let endpoint: URL
    let session: URLSession = .shared

    func loadCatalog() async throws -> LearningCatalog {
        let (data, response) = try await session.data(from: endpoint)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode(LearningCatalog.self, from: data)
    }
}
