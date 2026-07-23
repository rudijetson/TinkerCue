import Foundation

struct PublishedFeedback: Identifiable, Hashable, Sendable {
    let id: UUID
    let instructorName: String
    let decisionState: DecisionState
    let message: String
    let rubricAssessment: RubricAssessment
    let publishedAt: Date

    init(
        id: UUID = UUID(),
        instructorName: String,
        decisionState: DecisionState,
        message: String,
        rubricAssessment: RubricAssessment,
        publishedAt: Date = Date()
    ) {
        self.id = id
        self.instructorName = instructorName
        self.decisionState = decisionState
        self.message = message
        self.rubricAssessment = rubricAssessment
        self.publishedAt = publishedAt
    }
}

extension InstructorDecision {
    var canPublishFeedback: Bool {
        state != .pending && !normalizedFeedbackNote.isEmpty
    }

    var hasUnpublishedChanges: Bool {
        guard let publishedFeedback else {
            return state != .pending
                || !normalizedFeedbackNote.isEmpty
                || rubricAssessment.completedCount > 0
        }

        return publishedFeedback.decisionState != state
            || publishedFeedback.message != normalizedFeedbackNote
            || publishedFeedback.rubricAssessment != rubricAssessment
    }

    var normalizedFeedbackNote: String {
        note.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
