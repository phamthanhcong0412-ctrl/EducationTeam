import XCTest
@testable import EducationApp

final class EducationAppTests: XCTestCase {

    func testAccessControlHidesDraftAndRestrictsGroupOnly() {
        let draft = MockCatalog.lessons.first { $0.publicationStatus == .draft }!
        let archived = MockCatalog.lessons.first { $0.publicationStatus == .archived }!
        let groupOnly = MockCatalog.lessons.first { $0.visibility == .groupOnly }!
        let publicLesson = MockCatalog.lessons.first { $0.visibility == .public && $0.publicationStatus == .published }!

        XCTAssertFalse(AccessControl.isAccessible(draft, joinedGroupIds: ["group-grade3-a"]))
        XCTAssertFalse(AccessControl.isAccessible(archived, joinedGroupIds: ["group-grade3-a"]))
        XCTAssertTrue(AccessControl.isAccessible(publicLesson, joinedGroupIds: []))

        XCTAssertFalse(AccessControl.isAccessible(groupOnly, joinedGroupIds: []))
        XCTAssertTrue(AccessControl.isAccessible(groupOnly, joinedGroupIds: ["group-grade3-a"]))
    }

    func testLearningServiceFiltersLessons() {
        let expectation = expectation(description: "Filter Grade 3 math lessons")
        LearningStore.shared.simulationMode = .normal
        LearningService.getLessons(
            filter: LessonFilter(query: "Bảng nhân 6", gradeId: 3, subjectId: "math"),
            joinedGroupIds: [],
            complete: { lessons in
                XCTAssertEqual(lessons.count, 1)
                XCTAssertEqual(lessons.first?.id, "lesson-g3-math-1")
                expectation.fulfill()
            },
            error: { err in
                XCTFail("Unexpected error: \(err)")
            }
        )
        waitForExpectations(timeout: 2)
    }

    func testExerciseGradingAndTwoWrongHint() {
        let questions = MockCatalog.exercises["exercise-g3-math-1"]!
        let session = ExerciseGradingSession(questions: questions)

        session.selectOption("36")
        XCTAssertFalse(session.checkAnswer())
        XCTAssertFalse(session.shouldShowHint)

        session.selectOption("48")
        XCTAssertFalse(session.checkAnswer())
        XCTAssertTrue(session.shouldShowHint)

        session.selectOption("42")
        XCTAssertTrue(session.checkAnswer())
        XCTAssertEqual(session.firstTryCorrectCount, 0)
        XCTAssertEqual(session.reviewTopics, ["Bảng nhân 6"])
    }

    func testGuestToStudentProgressMergePreservesCompletionAndHigherProgress() {
        let older = Date(timeIntervalSince1970: 1_000)
        let newer = Date(timeIntervalSince1970: 2_000)

        let guest: [String: LessonProgress] = [
            "lesson-g3-math-1": LessonProgress(lessonId: "lesson-g3-math-1", videoPositionSeconds: 120, videoProgress: 0.6, isCompleted: true, updatedAt: newer, bestExerciseScore: 5, totalExercises: 5),
            "lesson-g1-math-1": LessonProgress(lessonId: "lesson-g1-math-1", videoPositionSeconds: 30, videoProgress: 0.2, isCompleted: false, updatedAt: newer)
        ]
        let account: [String: LessonProgress] = [
            "lesson-g3-math-1": LessonProgress(lessonId: "lesson-g3-math-1", videoPositionSeconds: 60, videoProgress: 0.3, isCompleted: false, updatedAt: older, bestExerciseScore: 3, totalExercises: 5),
            "lesson-g3-math-2": LessonProgress(lessonId: "lesson-g3-math-2", videoPositionSeconds: 180, videoProgress: 0.8, isCompleted: true, updatedAt: older)
        ]

        let merged = ProgressMerger.merge(guest: guest, account: account)
        XCTAssertEqual(merged.count, 3)
        XCTAssertEqual(merged["lesson-g3-math-1"]?.isCompleted, true)
        XCTAssertEqual(merged["lesson-g3-math-1"]?.videoProgress, 0.6)
        XCTAssertEqual(merged["lesson-g3-math-1"]?.bestExerciseScore, 5)
        XCTAssertEqual(merged["lesson-g3-math-2"]?.isCompleted, true)
        XCTAssertNotNil(merged["lesson-g1-math-1"])
    }
}
