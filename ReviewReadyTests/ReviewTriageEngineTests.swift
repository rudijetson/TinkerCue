import XCTest
@testable import ReviewReady

final class ReviewTriageEngineTests: XCTestCase {
    private let engine = ReviewTriageEngine()

    func testMissingSubmissionPromptsCheckInWithoutJudgingUnderstanding() {
        let result = engine.triage(
            submission(timing: .notSubmitted, components: [])
        )

        XCTAssertEqual(result.priority, .first)
        XCTAssertEqual(result.flags.count, 1)
        XCTAssertEqual(result.flags.first?.source, .timing)
        XCTAssertTrue(result.flags.first?.explanation.contains("before drawing any conclusion") == true)
    }

    func testAlternateFormatIsNotTreatedAsMissing() {
        let result = engine.triage(
            submission(
                components: [
                    ComponentResult(
                        kind: .evidence,
                        check: .needsInstructorCheck(reason: "Evidence is in a video."))
                ]
            )
        )

        XCTAssertEqual(result.priority, .check)
        XCTAssertEqual(result.flags.count, 1)
        XCTAssertEqual(result.flags.first?.title, "Confirm alternate format")
        XCTAssertTrue(result.flags.first?.explanation.contains("not treated as missing") == true)
    }

    func testSupportPreferencesDoNotChangeTriage() {
        let withoutPreferences = submission(student: Student(displayName: "Alex", age: 13))
        let withPreferences = submission(
            student: Student(
                displayName: "Alex",
                age: 13,
                supportPreferences: ["May respond in Spanish", "Uses audio reflection"]
            )
        )

        let baseline = engine.triage(withoutPreferences)
        let supported = engine.triage(withPreferences)

        XCTAssertEqual(baseline.priority, supported.priority)
        XCTAssertEqual(baseline.flags.map(\.source), supported.flags.map(\.source))
        XCTAssertEqual(baseline.flags.map(\.title), supported.flags.map(\.title))
    }

    func testEveryFlagIncludesAnExplanationAndEvidence() {
        let result = engine.triage(
            submission(
                timing: .late,
                rosterMatched: false,
                components: [ComponentResult(kind: .reflection, check: .notDetected)],
                conceptSignals: [
                    ConceptSignal(
                        concept: "loops",
                        observation: "The condition and repeated action may be swapped.",
                        needsConversation: true
                    )
                ]
            )
        )

        XCTAssertEqual(result.flags.count, 4)
        XCTAssertTrue(result.flags.allSatisfy { !$0.explanation.isEmpty })
        XCTAssertTrue(result.flags.allSatisfy { !$0.evidence.isEmpty })
    }

    func testCompleteSubmissionWithoutSignalsIsReadyForFeedback() {
        let result = engine.triage(submission())

        XCTAssertEqual(result.priority, .ready)
        XCTAssertTrue(result.flags.isEmpty)
    }

    @MainActor
    func testAssignmentBriefUsesTheSameFiveRequiredComponents() {
        let brief = ReviewStore.preview.assignmentBrief

        XCTAssertEqual(brief.assignmentTitle, "Obstacle-Avoidance Lab")
        XCTAssertEqual(brief.rubricCriteria.map(\.component), ComponentKind.allCases)
        XCTAssertTrue(brief.rubricCriteria.allSatisfy { !$0.expectation.isEmpty })
    }

    @MainActor
    func testFullSimulationReachesStudentResponseAndCanReset() {
        let store = ReviewStore.preview

        for _ in SimulationStage.allCases {
            store.advanceSimulation()
        }

        XCTAssertTrue(store.isSimulationComplete)
        XCTAssertEqual(store.simulationStage, .studentVoice)
        guard let example = store.submissions.first else {
            return XCTFail("Expected a dummy submission")
        }
        XCTAssertEqual(store.decision(for: example.id).state, .followUp)
        if case .submitted = store.decision(for: example.id).challenge {
            // Expected: the student response is attached to the review.
        } else {
            XCTFail("Expected an attached student response")
        }

        store.resetSimulation()

        XCTAssertEqual(store.simulationStage, .intake)
        XCTAssertFalse(store.isSimulationComplete)
        XCTAssertEqual(store.decision(for: example.id).state, .pending)
    }

    @MainActor
    func testSwitchingInstructorLoadsThatInstructorsDummyCohort() {
        let store = ReviewStore.preview
        let mariaFirstStudent = store.submissions.first?.student.displayName

        store.selectedInstructor = store.instructors[1]

        XCTAssertEqual(store.submissions.count, 24)
        XCTAssertEqual(store.submissions.first?.student.displayName, "Adrian Cole")
        XCTAssertNotEqual(store.submissions.first?.student.displayName, mariaFirstStudent)
    }

    @MainActor
    func testStudentUploadAppearsInInstructorQueueAndCanReset() {
        let store = ReviewStore.preview
        guard let missing = store.submissions.first(where: { $0.timing == .notSubmitted }) else {
            return XCTFail("Expected a missing dummy submission")
        }

        let receipt = store.submitDemoUpload(
            for: missing.student.id,
            format: .audio,
            reflection: "My evidence is in the audio recording."
        )

        let uploaded = store.submissions.first(where: { $0.id == missing.id })
        XCTAssertNotNil(receipt)
        XCTAssertEqual(receipt?.submissionID, missing.id)
        XCTAssertEqual(uploaded?.timing, .onTime)
        XCTAssertEqual(store.triagedSubmissions.first(where: { $0.id == missing.id })?.priority, .check)
        XCTAssertEqual(
            store.triagedSubmissions.first(where: { $0.id == missing.id })?.flags.first?.title,
            "Confirm alternate format"
        )

        store.resetAllDemoData()

        XCTAssertEqual(
            store.submissions.first(where: { $0.id == missing.id })?.timing,
            .notSubmitted
        )
        XCTAssertNil(store.lastUploadReceipt)
    }

    private func submission(
        student: Student = Student(displayName: "Alex Rivera", age: 13),
        timing: SubmissionTiming = .onTime,
        rosterMatched: Bool = true,
        components: [ComponentResult] = ComponentKind.allCases.map {
            ComponentResult(kind: $0, check: .found)
        },
        conceptSignals: [ConceptSignal] = []
    ) -> LabSubmission {
        LabSubmission(
            student: student,
            assignmentTitle: "Test Lab",
            submittedAt: timing == .notSubmitted ? nil : Date(),
            timing: timing,
            rosterMatched: rosterMatched,
            components: components,
            conceptSignals: conceptSignals,
            excerpt: nil
        )
    }
}
