import XCTest
@testable import EducationApp

/// Bộ Unit Test kiểm tra logic cốt lõi của ứng dụng "Học cùng cô" (bản 3 màn SwiftUI).
final class EducationAppTests: XCTestCase {
    private var testDefaults: UserDefaults!
    private var suiteName: String!

    override func setUp() {
        super.setUp()
        suiteName = "com.education.app.tests.\(UUID().uuidString)"
        testDefaults = UserDefaults(suiteName: suiteName)
    }

    override func tearDown() {
        testDefaults.removePersistentDomain(forName: suiteName)
        testDefaults = nil
        suiteName = nil
        super.tearDown()
    }

    func testInitialsHelper() {
        XCTAssertEqual(LearningHelpers.initials(from: "Gia Bảo"), "GB")
        XCTAssertEqual(LearningHelpers.initials(from: "Cô Minh Anh"), "MA")
        XCTAssertEqual(LearningHelpers.initials(from: "Thầy Nam"), "N")
        XCTAssertEqual(LearningHelpers.initials(from: ""), "HC")
    }

    func testPaddedNumber() {
        XCTAssertEqual(LearningHelpers.paddedNumber(1), "01")
        XCTAssertEqual(LearningHelpers.paddedNumber(12), "12")
        XCTAssertEqual(LearningHelpers.paddedNumber(0), "00")
    }

    func testAccessControlFiltersDraftAndGroupOnlyLessons() {
        let base = MockLearningRepository.makeSampleCatalog().lessons[0]

        let draft = Lesson(
            id: "draft-1", courseId: base.courseId, chapterId: base.chapterId, teacherId: base.teacherId,
            gradeId: 4, subjectId: "math", order: 1, title: "Nháp", summary: "",
            detailParagraph: nil, keyTakeaway: nil, durationLabel: "5 phút",
            youtubeVideoId: nil, youtubeStatus: .none, youtubeNote: nil, outlineId: nil,
            attachments: [], exercises: [], visibility: .isPublic, publicationStatus: .draft, allowedGroupIds: []
        )
        XCTAssertFalse(AccessControl.isAccessible(draft))

        let groupOnly = Lesson(
            id: "grp-1", courseId: base.courseId, chapterId: base.chapterId, teacherId: base.teacherId,
            gradeId: 4, subjectId: "math", order: 2, title: "Nhóm riêng", summary: "",
            detailParagraph: nil, keyTakeaway: nil, durationLabel: "5 phút",
            youtubeVideoId: nil, youtubeStatus: .none, youtubeNote: nil, outlineId: nil,
            attachments: [], exercises: [], visibility: .groupOnly, publicationStatus: .published, allowedGroupIds: ["g-4a"]
        )
        XCTAssertFalse(AccessControl.isAccessible(groupOnly, joinedGroupIds: []))
        XCTAssertTrue(AccessControl.isAccessible(groupOnly, joinedGroupIds: ["g-4a"]))
    }

    func testProgressHelperStatusMapping() {
        XCTAssertEqual(ProgressHelper.status(for: nil), .notStarted)
        XCTAssertEqual(
            ProgressHelper.status(for: LessonProgress(lessonId: "a", videoProgress: 0.5, isCompleted: false, updatedAt: Date())),
            .inProgress
        )
        XCTAssertEqual(
            ProgressHelper.status(for: LessonProgress(lessonId: "a", videoProgress: 1.0, isCompleted: true, updatedAt: Date())),
            .completed
        )
    }

    @MainActor
    func testInitialSeedMatchesStitchAndGradeSwitchPreservesHistory() {
        let store = LearningStore(defaults: testDefaults, storageKey: "test_seed")

        XCTAssertEqual(store.profile.gradeId, 4)
        XCTAssertEqual(store.lessonStatus(for: "les-m4-1"), .completed)
        XCTAssertEqual(store.lessonStatus(for: "les-m4-2"), .completed)
        XCTAssertEqual(store.lessonStatus(for: "les-m4-3"), .inProgress)
        XCTAssertTrue(store.savedLessonIds.contains("les-m4-3"))

        // Đổi sang lớp 2 không được làm mất tiến độ hay bài đã lưu
        store.setGrade(2)
        XCTAssertEqual(store.profile.gradeId, 2)
        XCTAssertEqual(store.lessonStatus(for: "les-m4-1"), .completed)
        XCTAssertTrue(store.savedLessonIds.contains("les-m4-3"))
    }

    @MainActor
    func testMarkOpenedDoesNotAutoCompleteAndToggleWorks() {
        let store = LearningStore(defaults: testDefaults, storageKey: "test_toggle")

        XCTAssertEqual(store.lessonStatus(for: "les-m4-4"), .notStarted)
        store.markOpened("les-m4-4")
        XCTAssertEqual(store.lessonStatus(for: "les-m4-4"), .inProgress)

        store.toggleCompleted("les-m4-4")
        XCTAssertEqual(store.lessonStatus(for: "les-m4-4"), .completed)

        store.toggleCompleted("les-m4-4")
        XCTAssertEqual(store.lessonStatus(for: "les-m4-4"), .inProgress)
    }
}
