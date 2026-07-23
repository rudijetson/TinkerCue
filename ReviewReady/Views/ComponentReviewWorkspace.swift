import SwiftUI

struct ComponentReviewWorkspace: View {
    let brief: AssignmentBrief
    let submission: LabSubmission
    @Binding var assessment: RubricAssessment
    let onSave: () -> Void

    @State private var showingRatingGuide = false

    var body: some View {
        VStack(spacing: 16) {
            summaryCard

            ForEach(brief.rubricCriteria) { criterion in
                ComponentAnswerAndScoreCard(
                    definition: criterion,
                    studentAnswer: submission.demoContent(for: criterion.component),
                    componentCheck: componentCheck(for: criterion.component),
                    rating: ratingBinding(for: criterion.component),
                    evidenceNote: evidenceBinding(for: criterion.component)
                )
            }

            saveCard
        }
    }

    private var summaryCard: some View {
        SectionCard {
            Text("ANSWER + SCORE WORKSPACE")
                .font(.caption2.weight(.bold))
                .tracking(1)
                .foregroundStyle(AppTheme.teal)

            Label("Review each answer beside its rubric", systemImage: "rectangle.split.2x1.fill")
                .font(.title3.bold())
                .foregroundStyle(AppTheme.navy)
                .padding(.top, 6)

            Text("The student’s words stay visible while you choose a rubric level and record the evidence for that score.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.top, 5)

            HStack(spacing: 12) {
                Text("\(assessment.completedCount) of \(assessment.totalCount)")
                    .font(.title3.bold())
                    .foregroundStyle(AppTheme.teal)
                Text(assessment.isComplete ? "components scored" : "components scored so far")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.navy)
            }
            .padding(.top, 16)
            .accessibilityElement(children: .combine)

            ProgressView(
                value: Double(assessment.completedCount),
                total: Double(assessment.totalCount)
            )
            .tint(AppTheme.teal)
            .padding(.top, 8)

            DisclosureGroup(isExpanded: $showingRatingGuide) {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(RubricRating.allCases) { rating in
                        VStack(alignment: .leading, spacing: 3) {
                            Text(rating.label)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(AppTheme.navy)
                            Text(rating.guidance)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .padding(.top, 12)
            } label: {
                Label("Open scoring guide", systemImage: "list.bullet.rectangle.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.navy)
            }
            .tint(AppTheme.teal)
            .padding(.top, 16)
        }
    }

    private var saveCard: some View {
        SectionCard {
            Label(
                assessment.isComplete ? "All component scores are ready" : "Save and return at any time",
                systemImage: assessment.isComplete ? "checkmark.seal.fill" : "square.and.arrow.down.fill"
            )
            .font(.headline)
            .foregroundStyle(assessment.isComplete ? AppTheme.teal : AppTheme.navy)

            Text("Only the instructor selects these scores. Automated component checks provide context but never change a rating.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.top, 5)

            Button(action: onSave) {
                Label(
                    assessment.isComplete ? "Save completed rubric" : "Save scoring progress",
                    systemImage: "checkmark.circle.fill"
                )
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(AppTheme.teal)
            .padding(.top, 14)
            .accessibilityIdentifier("save-inline-rubric")
        }
    }

    private func componentCheck(for component: ComponentKind) -> ComponentCheck? {
        submission.components.first(where: { $0.kind == component })?.check
    }

    private func ratingBinding(for component: ComponentKind) -> Binding<RubricRating?> {
        Binding(
            get: { assessment.criterion(for: component).rating },
            set: { assessment.setRating($0, for: component) }
        )
    }

    private func evidenceBinding(for component: ComponentKind) -> Binding<String> {
        Binding(
            get: { assessment.criterion(for: component).evidenceNote },
            set: { assessment.setEvidenceNote($0, for: component) }
        )
    }
}

private struct ComponentAnswerAndScoreCard: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    let definition: RubricCriterionDefinition
    let studentAnswer: String
    let componentCheck: ComponentCheck?
    @Binding var rating: RubricRating?
    @Binding var evidenceNote: String

    var body: some View {
        SectionCard {
            Label(definition.component.label, systemImage: componentIcon)
                .font(.headline)
                .foregroundStyle(AppTheme.navy)

            if horizontalSizeClass == .regular {
                HStack(alignment: .top, spacing: 16) {
                    studentAnswerPanel
                    Divider()
                    scoringPanel
                }
                .padding(.top, 14)
            } else {
                VStack(alignment: .leading, spacing: 14) {
                    studentAnswerPanel
                    Divider()
                    scoringPanel
                }
                .padding(.top, 14)
            }
        }
    }

    private var studentAnswerPanel: some View {
        VStack(alignment: .leading, spacing: 9) {
            Text("STUDENT ANSWER")
                .font(.caption2.weight(.bold))
                .tracking(0.8)
                .foregroundStyle(AppTheme.teal)

            Text(studentAnswer)
                .font(definition.component == .evidence ? .body.monospaced() : .body)
                .lineSpacing(3)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityIdentifier("student-answer-\(definition.component.rawValue)")

            if let componentCheck {
                componentStatus(componentCheck)
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }

    private var scoringPanel: some View {
        VStack(alignment: .leading, spacing: 9) {
            Text("RUBRIC SCORE")
                .font(.caption2.weight(.bold))
                .tracking(0.8)
                .foregroundStyle(AppTheme.teal)

            Text(definition.expectation)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Menu {
                ForEach(RubricRating.allCases) { option in
                    Button {
                        rating = option
                    } label: {
                        if rating == option {
                            Label(option.label, systemImage: "checkmark")
                        } else {
                            Text(option.label)
                        }
                    }
                }

                if rating != nil {
                    Divider()
                    Button("Clear score", role: .destructive) {
                        rating = nil
                    }
                }
            } label: {
                HStack {
                    Image(systemName: rating == nil ? "circle.dashed" : "checkmark.circle.fill")
                        .foregroundStyle(rating == nil ? Color.secondary : AppTheme.teal)
                    Text(rating?.label ?? "Choose a score")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(rating == nil ? Color.secondary : AppTheme.navy)
                    Spacer()
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(13)
                .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 12))
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.primary.opacity(0.1))
                }
            }
            .accessibilityLabel("Score for \(definition.component.label)")
            .accessibilityValue(rating?.label ?? "Not scored")
            .accessibilityIdentifier("rubric-rating-\(definition.component.rawValue)")

            Text("EVIDENCE FOR THIS SCORE")
                .font(.caption2.weight(.bold))
                .tracking(0.8)
                .foregroundStyle(AppTheme.teal)
                .padding(.top, 4)

            TextField(
                "Cite the answer, test result, or conversation.",
                text: $evidenceNote,
                axis: .vertical
            )
            .lineLimit(3...6)
            .textFieldStyle(.roundedBorder)
            .accessibilityLabel("Evidence note for \(definition.component.label)")
            .accessibilityIdentifier("rubric-note-\(definition.component.rawValue)")
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }

    @ViewBuilder
    private func componentStatus(_ check: ComponentCheck) -> some View {
        let presentation = statusPresentation(for: check)

        VStack(alignment: .leading, spacing: 4) {
            Label(presentation.label, systemImage: presentation.icon)
                .font(.caption.weight(.semibold))
                .foregroundStyle(presentation.color)

            if case let .needsInstructorCheck(reason) = check {
                Text(reason)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(presentation.background, in: RoundedRectangle(cornerRadius: 10))
    }

    private func statusPresentation(
        for check: ComponentCheck
    ) -> (label: String, icon: String, color: Color, background: Color) {
        switch check {
        case .found:
            ("Component located", "checkmark.circle.fill", AppTheme.teal, AppTheme.tealSoft)
        case .needsInstructorCheck:
            ("Verify the original format", "eye.circle.fill", Color.orange, AppTheme.goldSoft)
        case .notDetected:
            ("Component not confidently detected", "questionmark.circle.fill", AppTheme.coral, AppTheme.coralSoft)
        }
    }

    private var componentIcon: String {
        switch definition.component {
        case .question: "questionmark.circle.fill"
        case .design: "pencil.and.ruler.fill"
        case .codeOrBuild: "chevron.left.forwardslash.chevron.right"
        case .evidence: "chart.bar.doc.horizontal.fill"
        case .reflection: "quote.bubble.fill"
        }
    }
}
