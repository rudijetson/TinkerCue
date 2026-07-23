import XCTest
@testable import ReviewReady

@MainActor
final class FeedbackWorkflowTests: XCTestCase {
    func testSavingDraftDoesNotExposeFeedbackToStudent() {
        let store = ReviewStore.preview
        let submission = store.submissions[0]

        store.updateDecision(
            for: submission.id,
            state: .ready,
            note: "  Strong iteration across the three test runs.  "
        )

        let decision = store.decision(for: submission.id)
        XCTAssertEqual(decision.state, .ready)
        XCTAssertEqual(decision.note, "  Strong iteration across the three test runs.  ")
        XCTAssertNil(decision.publishedFeedback)
        XCTAssertTrue(decision.hasUnpublishedChanges)
    }

    func testPublishingFreezesTheStudentVisibleCopy() {
        let store = ReviewStore.preview
        let submission = store.submissions[0]

        var assessment = RubricAssessment()
        assessment.setRating(.meetsExpectations, for: .question)
        assessment.setEvidenceNote("The opening names a measurable stopping goal.", for: .question)
        store.updateRubricAssessment(for: submission.id, assessment: assessment)
        store.updateDecision(
            for: submission.id,
            state: .ready,
            note: "Your goal and first test are clearly connected."
        )

        let publishedAt = Date(timeIntervalSince1970: 1_700_000_000)
        let published = store.publishFeedback(for: submission.id, at: publishedAt)

        XCTAssertEqual(published?.message, "Your goal and first test are clearly connected.")
        XCTAssertEqual(published?.decisionState, .ready)
        XCTAssertEqual(published?.rubricAssessment.completedCount, 1)
        XCTAssertEqual(published?.publishedAt, publishedAt)

        store.updateDecision(
            for: submission.id,
            state: .followUp,
            note: "This revised draft is not published yet."
        )

        let revisedDecision = store.decision(for: submission.id)
        XCTAssertEqual(
            revisedDecision.publishedFeedback?.message,
            "Your goal and first test are clearly connected."
        )
        XCTAssertEqual(revisedDecision.publishedFeedback?.decisionState, .ready)
        XCTAssertTrue(revisedDecision.hasUnpublishedChanges)
    }

    func testStudentCannotRespondBeforeFeedbackIsPublished() {
        let store = ReviewStore.preview
        let submission = store.submissions[0]

        store.updateChallenge(for: submission.id, note: "I want to explain my test table.")
        store.acknowledgeFeedback(for: submission.id)

        XCTAssertEqual(store.decision(for: submission.id).challenge, .none)
    }

    func testStudentQuestionAndInstructorResolutionPreserveBothVoices() {
        let store = ReviewStore.preview
        let submission = store.submissions[0]

        store.updateDecision(
            for: submission.id,
            state: .followUp,
            note: "Let’s compare the sensor explanation with your test table."
        )
        XCTAssertNotNil(store.publishFeedback(for: submission.id))

        let studentNote = "The 0 and 100 values were examples, not my measured distances."
        let resolution = "We reviewed the table together and kept the score after clarifying the wording."
        store.updateChallenge(for: submission.id, note: studentNote)
        store.resolveChallenge(for: submission.id, note: resolution)

        guard case let .resolved(originalNote, savedResolution) = store.decision(for: submission.id).challenge else {
            return XCTFail("Expected a resolved student response")
        }
        XCTAssertEqual(originalNote, studentNote)
        XCTAssertEqual(savedResolution, resolution)
    }

    func testDummyDataIncludesPublishedAndChallengedExamples() {
        let store = ReviewStore.preview

        XCTAssertEqual(store.publishedFeedbackCount, 2)
        XCTAssertTrue(store.decisions.values.contains { decision in
            if case .submitted = decision.challenge { return true }
            return false
        })
    }
}
