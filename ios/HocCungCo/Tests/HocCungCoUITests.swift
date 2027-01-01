import XCTest

final class HocCungCoUITests: XCTestCase {
    func testOnboardingOpenLessonSaveAndStartExerciseFlow() {
        let app = XCUIApplication()
        app.launch()

        // 1. Complete 3 intro pages
        for _ in 0..<3 {
            let nextBtn = app.buttons["onboarding_next_button"]
            XCTAssertTrue(nextBtn.waitForExistence(timeout: 5))
            nextBtn.tap()
        }

        // 2. Select Grade 3 and finish onboarding
        let grade3 = app.buttons["grade_option_3"]
        XCTAssertTrue(grade3.waitForExistence(timeout: 5))
        grade3.tap()
        app.buttons["Tiếp tục"].tap()

        let finishBtn = app.buttons["onboarding_finish_button"]
        XCTAssertTrue(finishBtn.waitForExistence(timeout: 5))
        finishBtn.tap()

        // 3. Open Grade 3 lesson -> Save lesson -> Switch to Exercise tab -> Start Exercise
        let lessonTitle = app.staticTexts["Bảng nhân 6 và bài toán gấp một số lên nhiều lần"]
        XCTAssertTrue(lessonTitle.waitForExistence(timeout: 5))
        lessonTitle.tap()

        let saveBtn = app.buttons["lesson_save_button"]
        XCTAssertTrue(saveBtn.waitForExistence(timeout: 5))
        saveBtn.tap()

        app.buttons["Luyện tập"].tap()
        let startExercise = app.buttons["start_exercise_button"]
        XCTAssertTrue(startExercise.waitForExistence(timeout: 5))
        startExercise.tap()

        XCTAssertTrue(app.staticTexts["Câu 1/3"].waitForExistence(timeout: 5))
    }
}
