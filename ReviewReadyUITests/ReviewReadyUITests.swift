import XCTest

final class ReviewReadyUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
        XCUIDevice.shared.orientation = .portrait
    }

    func testStudentUploadScreenScrollsToBottomControls() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.navigationBars["TinkerCue"].waitForExistence(timeout: 5))
        app.buttons["Start student experience"].tap()
        XCTAssertTrue(app.navigationBars["Student portal"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["student-assignment-brief-button"].exists)

        let resetButton = app.buttons["Reset all dummy data"]
        XCTAssertTrue(resetButton.exists)
        XCTAssertFalse(resetButton.isHittable)

        for _ in 0..<5 {
            app.swipeUp()
        }

        XCTAssertTrue(resetButton.waitForExistence(timeout: 2))
        XCTAssertTrue(resetButton.isHittable)
    }

    func testInstructorCanOpenTheCompleteStudentSubmission() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.navigationBars["TinkerCue"].waitForExistence(timeout: 5))
        app.buttons["Open instructor workspace"].tap()
        XCTAssertTrue(app.tabBars.buttons["Queue"].waitForExistence(timeout: 5))

        let firstSubmission = app.buttons.matching(
            NSPredicate(format: "label BEGINSWITH %@", "Amina Hassan")
        ).firstMatch
        XCTAssertTrue(firstSubmission.waitForExistence(timeout: 5))
        firstSubmission.tap()

        XCTAssertFalse(app.tabBars.firstMatch.exists)

        let assignmentBrief = app.buttons["assignment-brief-button"]
        XCTAssertTrue(assignmentBrief.waitForExistence(timeout: 5))
        for _ in 0..<3 where !assignmentBrief.isHittable {
            app.swipeUp()
        }
        XCTAssertTrue(assignmentBrief.isHittable)
        assignmentBrief.tap()

        XCTAssertTrue(app.navigationBars["Assignment & rubric"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Learning goals"].exists)
        XCTAssertTrue(app.staticTexts["What to submit"].exists)
        XCTAssertTrue(app.staticTexts["How the work is reviewed"].exists)

        let rubricScreenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        rubricScreenshot.name = "Shared assignment and rubric"
        rubricScreenshot.lifetime = .keepAlways
        add(rubricScreenshot)

        app.buttons["Done"].tap()

        let openSubmission = app.buttons["open-complete-submission"]
        XCTAssertTrue(openSubmission.waitForExistence(timeout: 5))
        for _ in 0..<3 where !openSubmission.isHittable {
            app.swipeUp()
        }
        XCTAssertTrue(openSubmission.isHittable)
        openSubmission.tap()

        XCTAssertTrue(app.navigationBars["Complete submission"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["FICTIONAL SUBMISSION PREVIEW"].exists)
        XCTAssertTrue(app.staticTexts["Question or goal"].exists)

        let screenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        screenshot.name = "Complete student submission"
        screenshot.lifetime = .keepAlways
        add(screenshot)

        app.buttons["Done"].tap()
        let explanationHeading = app.staticTexts["Why the app prioritized this"]
        XCTAssertTrue(explanationHeading.waitForExistence(timeout: 5))
        for _ in 0..<32 where !explanationHeading.isHittable {
            app.swipeUp()
        }
        XCTAssertTrue(explanationHeading.isHittable)
        XCTAssertTrue(app.staticTexts["WHAT THE APP NOTICED"].exists)
        XCTAssertTrue(app.staticTexts["Suggested next step"].exists)

        let explanationScreenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        explanationScreenshot.name = "Plain-language suggested check"
        explanationScreenshot.lifetime = .keepAlways
        add(explanationScreenshot)
    }

    func testInstructorWorkspaceKeepsReferenceScreensUnderMore() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.navigationBars["TinkerCue"].waitForExistence(timeout: 5))
        app.buttons["Open instructor workspace"].tap()

        XCTAssertTrue(app.tabBars.buttons["Queue"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.tabBars.buttons.count, 3)
        app.tabBars.buttons["More"].tap()

        XCTAssertTrue(app.navigationBars["More"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["more-process-tour"].exists)
        XCTAssertTrue(app.buttons["more-safeguards"].exists)
        XCTAssertTrue(app.buttons["more-student-demo"].exists)

        let screenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        screenshot.name = "Focused instructor navigation"
        screenshot.lifetime = .keepAlways
        add(screenshot)

        app.buttons["more-process-tour"].tap()
        XCTAssertTrue(app.navigationBars["Workflow demo"].waitForExistence(timeout: 5))
        app.buttons["Done"].tap()
        XCTAssertTrue(app.navigationBars["More"].waitForExistence(timeout: 5))
    }

    func testInstructorCanSaveTeacherOwnedRubricEvidence() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.navigationBars["TinkerCue"].waitForExistence(timeout: 5))
        app.buttons["Open instructor workspace"].tap()

        let firstSubmission = app.buttons.matching(
            NSPredicate(format: "label BEGINSWITH %@", "Amina Hassan")
        ).firstMatch
        XCTAssertTrue(firstSubmission.waitForExistence(timeout: 5))
        firstSubmission.tap()

        let questionRating = app.buttons["rubric-rating-question"]
        XCTAssertTrue(questionRating.waitForExistence(timeout: 5))
        for _ in 0..<12 where !questionRating.isHittable {
            app.swipeUp()
        }
        XCTAssertTrue(questionRating.isHittable)
        questionRating.tap()

        let meetsExpectations = app.buttons["Meets expectations"]
        XCTAssertTrue(meetsExpectations.waitForExistence(timeout: 5))
        meetsExpectations.tap()
        XCTAssertEqual(questionRating.value as? String, "Meets expectations")

        let screenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        screenshot.name = "Teacher-owned rubric"
        screenshot.lifetime = .keepAlways
        add(screenshot)

        let evidenceNote = app.textFields["rubric-note-question"]
        XCTAssertTrue(evidenceNote.exists)
        evidenceNote.tap()
        evidenceNote.typeText("The opening states the intended stopping behavior.")

        let saveRubric = app.buttons["save-inline-rubric"]
        XCTAssertTrue(saveRubric.exists)
        for _ in 0..<24 where !saveRubric.isHittable {
            app.swipeUp()
        }
        XCTAssertTrue(saveRubric.isHittable)
        saveRubric.tap()

        XCTAssertTrue(app.navigationBars["Review write-up"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["1 of 5"].exists)
    }

    func testTeacherPublishesFeedbackAndStudentCanChallengeIt() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.navigationBars["TinkerCue"].waitForExistence(timeout: 5))
        app.buttons["Open instructor workspace"].tap()

        let firstSubmission = app.buttons.matching(
            NSPredicate(format: "label BEGINSWITH %@", "Amina Hassan")
        ).firstMatch
        XCTAssertTrue(firstSubmission.waitForExistence(timeout: 5))
        firstSubmission.tap()

        let feedbackDecision = app.segmentedControls["feedback-decision"]
        XCTAssertTrue(feedbackDecision.waitForExistence(timeout: 5))
        for _ in 0..<32 where !feedbackDecision.isHittable {
            app.swipeUp()
        }
        XCTAssertTrue(feedbackDecision.isHittable)
        feedbackDecision.buttons["Ready"].tap()

        let feedbackEditor = app.textViews["Instructor feedback and planning note"]
        XCTAssertTrue(feedbackEditor.exists)
        feedbackEditor.tap()
        feedbackEditor.typeText("Your test evidence clearly explains why you changed the stopping threshold.")

        let preview = app.buttons["preview-feedback"]
        for _ in 0..<5 where !preview.isHittable {
            app.swipeUp()
        }
        XCTAssertTrue(preview.isHittable)
        preview.tap()

        XCTAssertTrue(app.navigationBars["Feedback preview"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Student preview · Not yet shared"].exists)

        app.buttons["publish-feedback"].tap()
        let publishSheet = app.sheets["Publish this feedback?"]
        XCTAssertTrue(publishSheet.waitForExistence(timeout: 5))
        publishSheet.buttons["Publish to student"].tap()

        let openStudentView = app.buttons["open-published-student-view"]
        XCTAssertTrue(openStudentView.waitForExistence(timeout: 5))

        let publishedScreenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        publishedScreenshot.name = "Teacher-controlled feedback publication"
        publishedScreenshot.lifetime = .keepAlways
        add(publishedScreenshot)

        openStudentView.tap()
        XCTAssertTrue(app.navigationBars["Student portal"].waitForExistence(timeout: 5))

        let viewFeedback = app.buttons["view-published-feedback"]
        XCTAssertTrue(viewFeedback.waitForExistence(timeout: 5))
        viewFeedback.tap()

        XCTAssertTrue(app.navigationBars["Instructor feedback"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Your test evidence clearly explains why you changed the stopping threshold."].exists)

        let challenge = app.buttons["challenge-feedback"]
        XCTAssertTrue(challenge.waitForExistence(timeout: 5))
        for _ in 0..<20 where !challenge.isHittable {
            app.swipeUp()
        }
        XCTAssertTrue(challenge.isHittable)
        challenge.tap()

        let response = app.textViews["Question or challenge from Amina Hassan"]
        XCTAssertTrue(response.waitForExistence(timeout: 5))
        response.tap()
        response.typeText("Could we review how the sensor values connect to my table?")
        app.buttons["Send"].tap()

        XCTAssertTrue(app.navigationBars["Instructor feedback"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["“Could we review how the sensor values connect to my table?”"].exists)
    }

    func testRegularWidthKeepsQueueBesideInstructorReview() throws {
        XCUIDevice.shared.orientation = .landscapeLeft

        let app = XCUIApplication()
        app.launch()

        let windowFrame = app.windows.firstMatch.frame
        guard min(windowFrame.width, windowFrame.height) >= 700 else {
            throw XCTSkip("Regular-width workspace requires an iPad or Mac-sized window.")
        }

        XCTAssertTrue(app.navigationBars["TinkerCue"].waitForExistence(timeout: 5))
        app.buttons["Open instructor workspace"].tap()

        let splitSidebar = app.descendants(matching: .any)["instructor-split-sidebar"]
        XCTAssertTrue(splitSidebar.waitForExistence(timeout: 5))
        XCTAssertFalse(app.tabBars.firstMatch.exists)
        XCTAssertTrue(app.navigationBars["Review write-up"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Amina Hassan"].exists)
        XCTAssertTrue(app.buttons["regular-workspace-queue"].exists)
        XCTAssertTrue(app.buttons["regular-workspace-roster"].exists)

        let studentAnswer = app.staticTexts["student-answer-question"]
        let questionScore = app.buttons["rubric-rating-question"]
        XCTAssertTrue(studentAnswer.waitForExistence(timeout: 5))
        XCTAssertTrue(questionScore.waitForExistence(timeout: 5))
        for _ in 0..<8 where !studentAnswer.isHittable || !questionScore.isHittable {
            app.swipeUp()
        }
        XCTAssertTrue(studentAnswer.isHittable)
        XCTAssertTrue(questionScore.isHittable)
        XCTAssertLessThan(studentAnswer.frame.midX, questionScore.frame.midX)

        let screenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        screenshot.name = "Student answer beside rubric score"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testRegularWidthExperiencePickerUsesBalancedTwoColumnLayout() throws {
        let app = XCUIApplication()
        app.launch()

        let windowFrame = app.windows.firstMatch.frame
        guard min(windowFrame.width, windowFrame.height) >= 700 else {
            throw XCTSkip("Regular-width start screen requires an iPad or Mac-sized window.")
        }

        XCTAssertTrue(app.navigationBars["TinkerCue"].waitForExistence(timeout: 5))
        let heroTitle = app.staticTexts["One workflow, two clear experiences"]
        let studentButton = app.buttons["Start student experience"]
        let instructorButton = app.buttons["Open instructor workspace"]
        XCTAssertTrue(heroTitle.waitForExistence(timeout: 5))
        XCTAssertTrue(studentButton.waitForExistence(timeout: 5))
        XCTAssertTrue(instructorButton.waitForExistence(timeout: 5))
        XCTAssertLessThan(heroTitle.frame.minY, windowFrame.height * 0.3)
        XCTAssertLessThan(studentButton.frame.maxX, instructorButton.frame.minX)

        let screenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        screenshot.name = "Balanced regular-width experience picker"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }
}
