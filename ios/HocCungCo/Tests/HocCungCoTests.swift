import XCTest
@testable import HocCungCo

final class HocCungCoTests: XCTestCase {

    // 1. Access Control: draft hidden, groupOnly hidden unless member, public accessible
    func testAccessControlHidesDraftAndRestrictsGroupOnly() {
        let draft = MockCatalog.lessons.first { $0.publicationStatus == .draft }!
        let archived = MockCatalog.lessons.first { $0.publicationStatus == .archived }!
        let groupOnly = MockCatalog.lessons.first { $0.visibility == .groupOnly }!
        let publicLesson = MockCatalog.lessons.first { $0.visibility == .public && $0.publicationStatus == .published }!

        XCTAssertFalse(AccessControl.isAccessible(draft, joinedGroupIds: ["group-3a"]))
        XCTAssertFalse(AccessControl.isAccessible(archived, joinedGroupIds: ["group-3a"]))
        XCTAssertTrue(AccessControl.isAccessible(publicLesson, joinedGroupIds: []))

        XCTAssertFalse(AccessControl.isAccessible(groupOnly, joinedGroupIds: []))
        XCTAssertTrue(AccessControl.isAccessible(groupOnly, joinedGroupIds: ["group-3a"]))
    }

    // 2. Lesson Filtering by grade, subject, and query
    func testLessonFiltering() async throws {
        let repo = MockRepository()
        let page = try await repo.fetchLessons(
            filter: LessonFilter(query: "Bảng nhân 6", gradeId: 3, subjectId: "toan"),
            joinedGroupIds: [],
            page: 1,
            pageSize: 20
        )
        XCTAssertEqual(page.items.count, 1)
        XCTAssertEqual(page.items.first?.id, "l3-toan-1")
    }

    // 3. Exercise grading & automatic hint after 2 consecutive wrong attempts
    @MainActor
    func testExerciseGradingAndTwoWrongHint() {
        let questions = MockCatalog.exercises["ex-l3-toan-1"]!
        let vm = ExerciseViewModel(questions: questions)

        vm.selectedOption = "36" // wrong
        XCTAssertFalse(vm.checkAnswer())
        XCTAssertFalse(vm.shouldShowHint)

        vm.selectedOption = "48" // 2nd wrong attempt in a row
        XCTAssertFalse(vm.checkAnswer())
        XCTAssertTrue(vm.shouldShowHint)

        vm.selectedOption = "42" // correct
        XCTAssertTrue(vm.checkAnswer())
        XCTAssertEqual(vm.firstTryCorrectCount, 0) // required retries
        XCTAssertEqual(vm.reviewTopics, ["Bảng nhân 6"])
    }

    // 4. Non-destructive Guest -> Student Progress Merge
    func testGuestToStudentProgressMergePreservesCompletionAndHigherProgress() {
        let older = Date(timeIntervalSince1970: 1_000)
        let newer = Date(timeIntervalSince1970: 2_000)

        let guest: [String: LessonProgress] = [
            "l3-toan-1": LessonProgress(lessonId: "l3-toan-1", videoPositionSeconds: 120, videoProgress: 0.6, isCompleted: true, updatedAt: newer, bestExerciseScore: 5, totalExercises: 5),
            "l1-toan-1": LessonProgress(lessonId: "l1-toan-1", videoPositionSeconds: 30, videoProgress: 0.2, isCompleted: false, updatedAt: newer)
        ]
        let account: [String: LessonProgress] = [
            "l3-toan-1": LessonProgress(lessonId: "l3-toan-1", videoPositionSeconds: 60, videoProgress: 0.3, isCompleted: false, updatedAt: older, bestExerciseScore: 3, totalExercises: 5),
            "l3-toan-2": LessonProgress(lessonId: "l3-toan-2", videoPositionSeconds: 180, videoProgress: 0.8, isCompleted: true, updatedAt: older)
        ]

        let merged = ProgressMerger.merge(guest: guest, account: account)
        XCTAssertEqual(merged.count, 3)
        XCTAssertEqual(merged["l3-toan-1"]?.isCompleted, true)
        XCTAssertEqual(merged["l3-toan-1"]?.videoProgress, 0.6)
        XCTAssertEqual(merged["l3-toan-1"]?.bestExerciseScore, 5)
        XCTAssertEqual(merged["l3-toan-2"]?.isCompleted, true)
        XCTAssertNotNil(merged["l1-toan-1"])
    }
}
