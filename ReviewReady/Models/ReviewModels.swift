import Foundation

struct Instructor: Identifiable, Hashable, Sendable {
    let id: UUID
    let name: String
    let initials: String

    init(id: UUID = UUID(), name: String, initials: String) {
        self.id = id
        self.name = name
        self.initials = initials
    }
}

struct Student: Identifiable, Hashable, Sendable {
    let id: UUID
    let displayName: String
    let age: Int
    let supportPreferences: [String]

    init(
        id: UUID = UUID(),
        displayName: String,
        age: Int,
        supportPreferences: [String] = []
    ) {
        self.id = id
        self.displayName = displayName
        self.age = age
        self.supportPreferences = supportPreferences
    }
}

enum SubmissionTiming: String, Hashable, Sendable {
    case onTime
    case late
    case notSubmitted

    var label: String {
        switch self {
        case .onTime: "On time"
        case .late: "Submitted late"
        case .notSubmitted: "Not submitted"
        }
    }
}

enum ComponentKind: String, CaseIterable, Hashable, Sendable {
    case question
    case design
    case codeOrBuild
    case evidence
    case reflection

    var label: String {
        switch self {
        case .question: "Question or goal"
        case .design: "Design or approach"
        case .codeOrBuild: "Code or build notes"
        case .evidence: "Test evidence"
        case .reflection: "Reflection"
        }
    }
}

enum ComponentCheck: Hashable, Sendable {
    case found
    case needsInstructorCheck(reason: String)
    case notDetected

    var label: String {
        switch self {
        case .found: "Found"
        case .needsInstructorCheck: "Check format"
        case .notDetected: "Not detected"
        }
    }
}

struct ComponentResult: Identifiable, Hashable, Sendable {
    let kind: ComponentKind
    let check: ComponentCheck

    var id: ComponentKind { kind }
}

struct ConceptSignal: Identifiable, Hashable, Sendable {
    let id: UUID
    let concept: String
    let observation: String
    let needsConversation: Bool

    init(
        id: UUID = UUID(),
        concept: String,
        observation: String,
        needsConversation: Bool
    ) {
        self.id = id
        self.concept = concept
        self.observation = observation
        self.needsConversation = needsConversation
    }
}

enum ReviewPriority: Int, Comparable, Hashable, Sendable {
    case ready = 0
    case check = 1
    case first = 2

    static func < (lhs: ReviewPriority, rhs: ReviewPriority) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    var label: String {
        switch self {
        case .ready: "Ready for feedback"
        case .check: "Instructor check"
        case .first: "Review first"
        }
    }
}

enum FlagSource: String, Hashable, Sendable {
    case roster = "Roster check"
    case timing = "Submission timing"
    case completeness = "Component check"
    case concept = "Concept signal"
}

struct ReviewFlag: Identifiable, Hashable, Sendable {
    let id: UUID
    let source: FlagSource
    let title: String
    let explanation: String
    let evidence: String
    let priority: ReviewPriority

    init(
        id: UUID = UUID(),
        source: FlagSource,
        title: String,
        explanation: String,
        evidence: String,
        priority: ReviewPriority
    ) {
        self.id = id
        self.source = source
        self.title = title
        self.explanation = explanation
        self.evidence = evidence
        self.priority = priority
    }
}

struct LabSubmission: Identifiable, Hashable, Sendable {
    let id: UUID
    let student: Student
    let assignmentTitle: String
    let submittedAt: Date?
    let timing: SubmissionTiming
    let rosterMatched: Bool
    let components: [ComponentResult]
    let conceptSignals: [ConceptSignal]
    let excerpt: String?

    init(
        id: UUID = UUID(),
        student: Student,
        assignmentTitle: String,
        submittedAt: Date?,
        timing: SubmissionTiming,
        rosterMatched: Bool = true,
        components: [ComponentResult],
        conceptSignals: [ConceptSignal] = [],
        excerpt: String? = nil
    ) {
        self.id = id
        self.student = student
        self.assignmentTitle = assignmentTitle
        self.submittedAt = submittedAt
        self.timing = timing
        self.rosterMatched = rosterMatched
        self.components = components
        self.conceptSignals = conceptSignals
        self.excerpt = excerpt
    }
}

enum DecisionState: String, CaseIterable, Hashable, Sendable {
    case pending
    case ready
    case followUp

    var label: String {
        switch self {
        case .pending: "Not reviewed"
        case .ready: "Ready for next session"
        case .followUp: "Plan a follow-up"
        }
    }
}

enum ChallengeStatus: Hashable, Sendable {
    case none
    case acknowledged
    case submitted(note: String)
    case resolved(originalNote: String, resolution: String)

    var label: String {
        switch self {
        case .none: "No challenge"
        case .acknowledged: "Student acknowledged feedback"
        case .submitted: "Student response received"
        case .resolved: "Resolved with student"
        }
    }
}

struct InstructorDecision: Hashable, Sendable {
    var state: DecisionState
    var note: String
    var rubricAssessment: RubricAssessment
    var challenge: ChallengeStatus
    var publishedFeedback: PublishedFeedback?

    init(
        state: DecisionState = .pending,
        note: String = "",
        rubricAssessment: RubricAssessment = RubricAssessment(),
        challenge: ChallengeStatus = .none,
        publishedFeedback: PublishedFeedback? = nil
    ) {
        self.state = state
        self.note = note
        self.rubricAssessment = rubricAssessment
        self.challenge = challenge
        self.publishedFeedback = publishedFeedback
    }
}

struct TriagedSubmission: Identifiable, Hashable, Sendable {
    let submission: LabSubmission
    let flags: [ReviewFlag]

    var id: UUID { submission.id }
    var priority: ReviewPriority { flags.map(\.priority).max() ?? .ready }
}

enum DemoUploadFormat: String, CaseIterable, Identifiable, Hashable, Sendable {
    case document
    case audio
    case video
    case photo

    var id: Self { self }

    var label: String {
        switch self {
        case .document: "Document"
        case .audio: "Audio"
        case .video: "Video"
        case .photo: "Photos"
        }
    }

    var icon: String {
        switch self {
        case .document: "doc.fill"
        case .audio: "waveform"
        case .video: "video.fill"
        case .photo: "photo.stack.fill"
        }
    }

    var sampleFilename: String {
        switch self {
        case .document: "obstacle-lab.pdf"
        case .audio: "lab-reflection.m4a"
        case .video: "robot-test-runs.mov"
        case .photo: "lab-notebook-photos.zip"
        }
    }
}

struct DemoUploadReceipt: Identifiable, Hashable, Sendable {
    let id: UUID
    let submissionID: UUID
    let studentName: String
    let assignmentTitle: String
    let filename: String
    let submittedAt: Date
    let queueLabel: String

    init(
        id: UUID = UUID(),
        submissionID: UUID,
        studentName: String,
        assignmentTitle: String,
        filename: String,
        submittedAt: Date,
        queueLabel: String
    ) {
        self.id = id
        self.submissionID = submissionID
        self.studentName = studentName
        self.assignmentTitle = assignmentTitle
        self.filename = filename
        self.submittedAt = submittedAt
        self.queueLabel = queueLabel
    }
}
