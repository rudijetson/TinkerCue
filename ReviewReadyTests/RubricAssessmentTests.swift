import XCTest
@testable import ReviewReady

final class RubricAssessmentTests: XCTestCase {
    func testRubricStartsUnratedAndMatchesAssignmentCriteria() {
        let assessment = RubricAssessment()

        XCTAssertEqual(assessment.criteria.map(\.component), ComponentKind.allCases)
        XCTAssertEqual(assessment.completedCount, 0)
        XCTAssertFalse(assessment.isComplete)
        XCTAssertTrue(assessment.criteria.allSatisfy { $0.rating == nil })
    }

    func testCompletionRequiresAnInstructorRatingForEveryCriterion() {
        var assessment = RubricAssessment()

        for component in ComponentKind.allCases.dropLast() {
            assessment.setRating(.meetsExpectations, for: component)
        }

        XCTAssertEqual(assessment.completedCount, 4)
        XCTAssertFalse(assessment.isComplete)

        assessment.setRating(.developing, for: .reflection)

        XCTAssertEqual(assessment.completedCount, 5)
        XCTAssertTrue(assessment.isComplete)
    }

    @MainActor
    func testStorePersistsInstructorRatingAndEvidenceWithoutChangingTriage() {
        let store = ReviewStore.preview
        guard let submission = store.submissions.first else {
            return XCTFail("Expected a fictional submission")
        }
        let priorityBeforeAssessment = store.triagedSubmissions.first(where: { $0.id == submission.id })?.priority

        var assessment = store.decision(for: submission.id).rubricAssessment
        assessment.setRating(.meetsExpectations, for: .question)
        assessment.setEvidenceNote(
            "The first paragraph states the intended stopping behavior.",
            for: .question
        )
        store.updateRubricAssessment(for: submission.id, assessment: assessment)

        let saved = store.decision(for: submission.id).rubricAssessment
        XCTAssertEqual(saved.criterion(for: .question).rating, .meetsExpectations)
        XCTAssertEqual(
            saved.criterion(for: .question).evidenceNote,
            "The first paragraph states the intended stopping behavior."
        )
        XCTAssertEqual(store.decision(for: submission.id).state, .pending)
        XCTAssertEqual(
            store.triagedSubmissions.first(where: { $0.id == submission.id })?.priority,
            priorityBeforeAssessment
        )
    }

    @MainActor
    func testDummyDataIncludesCompleteAndInProgressRubrics() {
        let store = ReviewStore.preview
        guard
            let grace = store.submissions.first(where: { $0.student.displayName == "Grace Lee" }),
            let imani = store.submissions.first(where: { $0.student.displayName == "Imani Johnson" })
        else {
            return XCTFail("Expected the rubric demo students")
        }

        XCTAssertTrue(store.decision(for: grace.id).rubricAssessment.isComplete)
        XCTAssertEqual(store.decision(for: imani.id).rubricAssessment.completedCount, 2)
    }

    @MainActor
    func testResetRemovesNewRubricWorkAndRestoresDummyAssessments() {
        let store = ReviewStore.preview
        guard let amina = store.submissions.first else {
            return XCTFail("Expected a fictional submission")
        }

        var assessment = RubricAssessment()
        assessment.setRating(.developing, for: .question)
        store.updateRubricAssessment(for: amina.id, assessment: assessment)
        XCTAssertEqual(store.decision(for: amina.id).rubricAssessment.completedCount, 1)

        store.resetAllDemoData()

        XCTAssertEqual(store.decision(for: amina.id).rubricAssessment.completedCount, 0)
    }
}
