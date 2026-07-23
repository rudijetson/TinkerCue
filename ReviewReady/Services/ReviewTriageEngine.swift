import Foundation

struct ReviewTriageEngine: Sendable {
    func triage(_ submission: LabSubmission) -> TriagedSubmission {
        var flags: [ReviewFlag] = []

        if !submission.rosterMatched {
            flags.append(
                ReviewFlag(
                    source: .roster,
                    title: "Confirm roster match",
                    explanation: "The submitted name did not confidently match the class roster.",
                    evidence: "No exact roster identifier was found.",
                    priority: .first
                )
            )
        }

        switch submission.timing {
        case .notSubmitted:
            flags.append(
                ReviewFlag(
                    source: .timing,
                    title: "Check in about submission",
                    explanation: "No lab write-up is visible yet. Follow up before drawing any conclusion about participation or understanding.",
                    evidence: "The platform has no file linked to this roster entry.",
                    priority: .first
                )
            )
        case .late:
            flags.append(
                ReviewFlag(
                    source: .timing,
                    title: "Submitted after due time",
                    explanation: "Timing is shown for planning only and does not affect the understanding check.",
                    evidence: "The platform timestamp is later than the posted due time.",
                    priority: .check
                )
            )
        case .onTime:
            break
        }

        let notDetected = submission.components.filter { $0.check == .notDetected }
        if !notDetected.isEmpty {
            let names = notDetected.map(\.kind.label).joined(separator: ", ")
            flags.append(
                ReviewFlag(
                    source: .completeness,
                    title: "Required component not detected",
                    explanation: "The automated check could not locate one or more expected sections. Confirm the student’s format before following up.",
                    evidence: "Not detected: \(names).",
                    priority: .first
                )
            )
        }

        let formatChecks = submission.components.compactMap { result -> String? in
            guard case let .needsInstructorCheck(reason) = result.check else { return nil }
            return "\(result.kind.label): \(reason)"
        }
        if !formatChecks.isEmpty {
            flags.append(
                ReviewFlag(
                    source: .completeness,
                    title: "Confirm alternate format",
                    explanation: "A component may be present in a format the automated check cannot interpret. This is not treated as missing.",
                    evidence: formatChecks.joined(separator: " • "),
                    priority: .check
                )
            )
        }

        for signal in submission.conceptSignals where signal.needsConversation {
            flags.append(
                ReviewFlag(
                    source: .concept,
                    title: "Check the \(signal.concept) explanation",
                    explanation: "Two details in the submission may not align. Review the student’s original work before deciding whether a conversation would help.",
                    evidence: signal.observation,
                    priority: .first
                )
            )
        }

        return TriagedSubmission(submission: submission, flags: flags)
    }
}
