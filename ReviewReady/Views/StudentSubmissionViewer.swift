import SwiftUI

struct DemoSubmissionAttachment {
    let filename: String
    let formatLabel: String
    let icon: String

    init(submission: LabSubmission, uploadedFilename: String?) {
        let alternateFormatReason = submission.components.compactMap { result -> String? in
            guard case let .needsInstructorCheck(reason) = result.check else { return nil }
            return reason.lowercased()
        }.joined(separator: " ")

        if let uploadedFilename {
            filename = uploadedFilename
        } else if alternateFormatReason.contains("video") || submission.excerpt?.localizedCaseInsensitiveContains("video") == true {
            filename = "robot-test-runs.mov"
        } else if alternateFormatReason.contains("photo") {
            filename = "lab-notebook-photos.zip"
        } else {
            filename = "obstacle-avoidance-lab.pdf"
        }

        switch URL(fileURLWithPath: filename).pathExtension.lowercased() {
        case "m4a", "mp3", "wav":
            formatLabel = "Audio reflection"
            icon = "waveform"
        case "mov", "mp4":
            formatLabel = "Video submission"
            icon = "play.rectangle.fill"
        case "zip", "jpg", "jpeg", "png":
            formatLabel = "Notebook photos"
            icon = "photo.stack.fill"
        default:
            formatLabel = "Lab document"
            icon = "doc.richtext.fill"
        }
    }
}

struct StudentSubmissionViewer: View {
    @Environment(\.dismiss) private var dismiss

    let submission: LabSubmission
    let attachment: DemoSubmissionAttachment

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    submissionHeader

                    ForEach(ComponentKind.allCases, id: \.self) { component in
                        SubmissionWorkSection(
                            component: component,
                            content: submission.demoContent(for: component),
                            automatedCheck: submission.components.first(where: { $0.kind == component })?.check
                        )
                    }

                    Label(
                        "This is fictional student work created for the prototype.",
                        systemImage: "person.crop.circle.badge.checkmark"
                    )
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 4)
                }
                .padding(16)
                .padding(.bottom, 40)
            }
            .scrollIndicators(.visible)
            .scrollBounceBehavior(.always, axes: .vertical)
            .background(AppTheme.canvas)
            .accessibilityIdentifier("complete-submission-viewer")
            .navigationTitle("Complete submission")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private var submissionHeader: some View {
        SectionCard {
            Text("FICTIONAL SUBMISSION PREVIEW")
                .font(.caption.weight(.bold))
                .tracking(1.1)
                .foregroundStyle(AppTheme.teal)

            Text(submission.assignmentTitle)
                .font(.title2.bold())
                .foregroundStyle(AppTheme.navy)
                .padding(.top, 5)

            Text(submission.student.displayName)
                .font(.subheadline.weight(.semibold))
                .padding(.top, 3)

            Divider().padding(.vertical, 12)

            Label(attachment.filename, systemImage: attachment.icon)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AppTheme.navy)

            if let submittedAt = submission.submittedAt {
                Label {
                    Text(submittedAt, format: .dateTime.month().day().hour().minute())
                } icon: {
                    Image(systemName: "clock")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.top, 7)
            }

            Text("Review this source material before accepting or dismissing any suggested check.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .padding(.top, 12)
        }
    }

}

extension LabSubmission {
    func demoContent(for component: ComponentKind) -> String {
        let concepts = Set(conceptSignals.map(\.concept))

        switch component {
        case .question:
            return "How can we program the robot to detect an obstacle, stop safely, and turn before making contact?"
        case .design:
            if concepts.contains("controlled testing") {
                return "We tested the robot on the same track. For the second run, we increased motor speed and moved the distance sensor closer to the front edge."
            }
            return "We mounted the distance sensor at the front of the robot, tested it against a cardboard wall, and adjusted the stopping threshold after each run."
        case .codeOrBuild:
            if concepts.contains("loop conditions") {
                return "Repeat while distance is greater than the stopping threshold. Read the sensor, move forward, and turn when the condition becomes false."
            }
            return "Read distance_cm. If distance_cm is below 25, stop both motors and turn right. Otherwise, continue moving forward."
        case .evidence:
            if concepts.contains("sensor thresholds") {
                return "Run 1: sensor 18 cm, stopped 20 cm from wall\nRun 2: sensor 42 cm, continued forward\nRun 3: sensor 67 cm, continued forward"
            }
            if concepts.contains("controlled testing") {
                return "Run 1: speed 50%, sensor position 8 cm, stopped 34 cm away\nRun 2: speed 70%, sensor position 12 cm, stopped 25 cm away\nRun 3: speed 70%, sensor position 12 cm, stopped 26 cm away"
            }
            return "Three runs were recorded. The robot stopped before the wall in runs two and three after the threshold was adjusted from 15 cm to 25 cm."
        case .reflection:
            return excerpt ?? "No reflection text was available in the imported file."
        }
    }
}

private struct SubmissionWorkSection: View {
    let component: ComponentKind
    let content: String
    let automatedCheck: ComponentCheck?

    var body: some View {
        SectionCard {
            Label(component.label, systemImage: icon)
                .font(.headline)
                .foregroundStyle(AppTheme.navy)

            if let automatedCheck, automatedCheck != .found {
                Label(checkNote(for: automatedCheck), systemImage: "eye.circle.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.orange)
                    .padding(.top, 8)
            }

            Text(content)
                .font(component == .evidence ? .body.monospaced() : .body)
                .lineSpacing(3)
                .textSelection(.enabled)
                .padding(.top, 10)
        }
    }

    private var icon: String {
        switch component {
        case .question: "questionmark.circle.fill"
        case .design: "pencil.and.ruler.fill"
        case .codeOrBuild: "chevron.left.forwardslash.chevron.right"
        case .evidence: "chart.bar.doc.horizontal.fill"
        case .reflection: "quote.bubble.fill"
        }
    }

    private func checkNote(for check: ComponentCheck) -> String {
        switch check {
        case .found:
            "The app located this component."
        case let .needsInstructorCheck(reason):
            "Verify in the original format: \(reason)"
        case .notDetected:
            "The automated check did not confidently identify this section. Review it directly."
        }
    }
}
