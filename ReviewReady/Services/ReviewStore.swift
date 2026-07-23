import Foundation
import Observation

@MainActor
@Observable
final class ReviewStore {
    let instructors: [Instructor]
    let assignmentBrief: AssignmentBrief
    var selectedInstructor: Instructor {
        didSet {
            guard let cohort = submissionsByInstructor[selectedInstructor.id] else { return }
            submissions = cohort
            selectedFilter = .all
            searchText = ""
        }
    }
    var submissions: [LabSubmission]
    var decisions: [UUID: InstructorDecision]
    var selectedFilter: QueueFilter = .all
    var searchText = ""
    var simulationStage: SimulationStage = .intake
    var isSimulationComplete = false
    var lastUploadReceipt: DemoUploadReceipt?

    private let triageEngine: ReviewTriageEngine
    private let initialDecisions: [UUID: InstructorDecision]
    private var submissionsByInstructor: [UUID: [LabSubmission]]
    private let initialSubmissionsByInstructor: [UUID: [LabSubmission]]

    init(
        instructors: [Instructor],
        selectedInstructor: Instructor,
        submissions: [LabSubmission],
        submissionsByInstructor: [UUID: [LabSubmission]]? = nil,
        decisions: [UUID: InstructorDecision] = [:],
        assignmentBrief: AssignmentBrief = .obstacleAvoidance,
        triageEngine: ReviewTriageEngine = ReviewTriageEngine()
    ) {
        self.instructors = instructors
        self.assignmentBrief = assignmentBrief
        self.selectedInstructor = selectedInstructor
        self.submissions = submissions
        self.decisions = decisions
        self.initialDecisions = decisions
        let cohorts = submissionsByInstructor ?? [selectedInstructor.id: submissions]
        self.submissionsByInstructor = cohorts
        self.initialSubmissionsByInstructor = cohorts
        self.triageEngine = triageEngine
    }

    var triagedSubmissions: [TriagedSubmission] {
        submissions
            .map(triageEngine.triage)
            .sorted {
                if $0.priority != $1.priority { return $0.priority > $1.priority }
                return $0.submission.student.displayName < $1.submission.student.displayName
            }
    }

    var filteredSubmissions: [TriagedSubmission] {
        triagedSubmissions.filter { item in
            let matchesFilter: Bool
            switch selectedFilter {
            case .all: matchesFilter = true
            case .reviewFirst: matchesFilter = item.priority == .first
            case .instructorCheck: matchesFilter = item.priority == .check
            case .ready: matchesFilter = item.priority == .ready
            case .notReviewed: matchesFilter = decision(for: item.id).state == .pending
            }

            let matchesSearch = searchText.isEmpty
                || item.submission.student.displayName.localizedCaseInsensitiveContains(searchText)
                || item.submission.assignmentTitle.localizedCaseInsensitiveContains(searchText)
            return matchesFilter && matchesSearch
        }
    }

    var reviewedCount: Int {
        submissions.lazy.filter { self.decision(for: $0.id).state != .pending }.count
    }

    var missingCount: Int {
        submissions.lazy.filter { $0.timing == .notSubmitted }.count
    }

    var reviewFirstCount: Int {
        triagedSubmissions.lazy.filter { $0.priority == .first }.count
    }

    var publishedFeedbackCount: Int {
        submissions.lazy.filter { self.decision(for: $0.id).publishedFeedback != nil }.count
    }

    func decision(for submissionID: UUID) -> InstructorDecision {
        decisions[submissionID] ?? InstructorDecision()
    }

    func updateDecision(
        for submissionID: UUID,
        state: DecisionState,
        note: String
    ) {
        var decision = decision(for: submissionID)
        decision.state = state
        decision.note = note
        decisions[submissionID] = decision
    }

    func updateRubricAssessment(
        for submissionID: UUID,
        assessment: RubricAssessment
    ) {
        var decision = decision(for: submissionID)
        decision.rubricAssessment = assessment
        decisions[submissionID] = decision
    }

    func updateChallenge(for submissionID: UUID, note: String) {
        guard decision(for: submissionID).publishedFeedback != nil else { return }
        var decision = decision(for: submissionID)
        decision.challenge = .submitted(note: note)
        decisions[submissionID] = decision
    }

    @discardableResult
    func publishFeedback(
        for submissionID: UUID,
        at publishedAt: Date = Date()
    ) -> PublishedFeedback? {
        var decision = decision(for: submissionID)
        guard decision.canPublishFeedback else { return nil }

        decision.note = decision.normalizedFeedbackNote
        let published = PublishedFeedback(
            instructorName: selectedInstructor.name,
            decisionState: decision.state,
            message: decision.note,
            rubricAssessment: decision.rubricAssessment,
            publishedAt: publishedAt
        )
        decision.publishedFeedback = published
        decisions[submissionID] = decision
        return published
    }

    func acknowledgeFeedback(for submissionID: UUID) {
        guard decision(for: submissionID).publishedFeedback != nil else { return }
        var decision = decision(for: submissionID)
        decision.challenge = .acknowledged
        decisions[submissionID] = decision
    }

    func resolveChallenge(for submissionID: UUID, note: String) {
        var decision = decision(for: submissionID)
        guard case let .submitted(originalNote) = decision.challenge else { return }
        let resolution = note.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !resolution.isEmpty else { return }
        decision.challenge = .resolved(originalNote: originalNote, resolution: resolution)
        decisions[submissionID] = decision
    }

    func advanceSimulation() {
        guard !isSimulationComplete else { return }

        switch simulationStage {
        case .instructorReview:
            if let example = submissions.first {
                updateDecision(
                    for: example.id,
                    state: .followUp,
                    note: "Start with Amina’s variable sensor readings, then invite her to demonstrate how she chose the stopping threshold."
                )
                publishFeedback(for: example.id)
            }
        case .studentVoice:
            if let example = submissions.first {
                updateChallenge(
                    for: example.id,
                    note: "I wrote 0 and 100 as examples. My table has the readings from each test."
                )
            }
            isSimulationComplete = true
            return
        default:
            break
        }

        if let next = SimulationStage(rawValue: simulationStage.rawValue + 1) {
            simulationStage = next
        }
    }

    func goBackInSimulation() {
        guard simulationStage.rawValue > 0 else { return }
        isSimulationComplete = false
        simulationStage = SimulationStage(rawValue: simulationStage.rawValue - 1) ?? .intake
    }

    func resetSimulation() {
        simulationStage = .intake
        isSimulationComplete = false
        decisions = initialDecisions
    }

    @discardableResult
    func submitDemoUpload(
        for studentID: UUID,
        format: DemoUploadFormat,
        reflection: String
    ) -> DemoUploadReceipt? {
        guard let index = submissions.firstIndex(where: { $0.student.id == studentID }) else {
            return nil
        }

        let previous = submissions[index]
        let submittedAt = Date()
        var components = ComponentKind.allCases.map {
            ComponentResult(kind: $0, check: .found)
        }

        let alternateFormatCheck: (ComponentKind, String)?
        switch format {
        case .document:
            alternateFormatCheck = nil
        case .audio:
            alternateFormatCheck = (.evidence, "Evidence is included in the audio upload.")
        case .video:
            alternateFormatCheck = (.evidence, "Evidence is included in the linked video.")
        case .photo:
            alternateFormatCheck = (.design, "Design notes are included as notebook photos.")
        }

        if let alternateFormatCheck {
            components = components.map { component in
                component.kind == alternateFormatCheck.0
                    ? ComponentResult(
                        kind: component.kind,
                        check: .needsInstructorCheck(reason: alternateFormatCheck.1)
                    )
                    : component
            }
        }

        let updated = LabSubmission(
            id: previous.id,
            student: previous.student,
            assignmentTitle: previous.assignmentTitle,
            submittedAt: submittedAt,
            timing: .onTime,
            rosterMatched: true,
            components: components,
            conceptSignals: [],
            excerpt: reflection.trimmingCharacters(in: .whitespacesAndNewlines)
        )

        submissions[index] = updated
        submissionsByInstructor[selectedInstructor.id] = submissions
        decisions[updated.id] = InstructorDecision()

        let queueLabel = triageEngine.triage(updated).priority.label
        let receipt = DemoUploadReceipt(
            submissionID: updated.id,
            studentName: updated.student.displayName,
            assignmentTitle: updated.assignmentTitle,
            filename: format.sampleFilename,
            submittedAt: submittedAt,
            queueLabel: queueLabel
        )
        lastUploadReceipt = receipt
        return receipt
    }

    func resetAllDemoData() {
        submissionsByInstructor = initialSubmissionsByInstructor
        submissions = initialSubmissionsByInstructor[selectedInstructor.id] ?? submissions
        decisions = initialDecisions
        selectedFilter = .all
        searchText = ""
        simulationStage = .intake
        isSimulationComplete = false
        lastUploadReceipt = nil
    }
}

enum QueueFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case reviewFirst = "Review first"
    case instructorCheck = "Check"
    case ready = "Ready"
    case notReviewed = "Not reviewed"

    var id: Self { self }
}

enum SimulationStage: Int, CaseIterable, Identifiable {
    case intake
    case roster
    case completeness
    case triage
    case instructorReview
    case supportPlan
    case studentVoice

    var id: Self { self }

    var title: String {
        switch self {
        case .intake: "Cloud intake"
        case .roster: "Roster match"
        case .completeness: "Component check"
        case .triage: "Explainable queue"
        case .instructorReview: "Instructor review"
        case .supportPlan: "Session support"
        case .studentVoice: "Student voice"
        }
    }

    var shortTitle: String {
        switch self {
        case .intake: "Intake"
        case .roster: "Match"
        case .completeness: "Check"
        case .triage: "Triage"
        case .instructorReview: "Decide"
        case .supportPlan: "Support"
        case .studentVoice: "Respond"
        }
    }

    var icon: String {
        switch self {
        case .intake: "icloud.and.arrow.down.fill"
        case .roster: "person.text.rectangle.fill"
        case .completeness: "checklist"
        case .triage: "line.3.horizontal.decrease.circle.fill"
        case .instructorReview: "person.badge.key.fill"
        case .supportPlan: "calendar.badge.checkmark"
        case .studentVoice: "bubble.left.and.bubble.right.fill"
        }
    }

    var actionLabel: String {
        switch self {
        case .intake: "Import 21 submissions"
        case .roster: "Confirm roster results"
        case .completeness: "Check available files"
        case .triage: "Build review queue"
        case .instructorReview: "Save instructor decision"
        case .supportPlan: "Prepare Saturday support"
        case .studentVoice: "Record response and finish"
        }
    }
}
