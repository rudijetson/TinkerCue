import SwiftUI

struct RubricAssessmentView: View {
    @Environment(\.dismiss) private var dismiss

    let brief: AssignmentBrief
    let studentName: String
    let componentResults: [ComponentResult]
    let onSave: (RubricAssessment) -> Void

    @State private var assessment: RubricAssessment
    @State private var showingRatingGuide = false

    init(
        brief: AssignmentBrief,
        studentName: String,
        componentResults: [ComponentResult],
        initialAssessment: RubricAssessment,
        onSave: @escaping (RubricAssessment) -> Void
    ) {
        self.brief = brief
        self.studentName = studentName
        self.componentResults = componentResults
        self.onSave = onSave
        _assessment = State(initialValue: initialAssessment)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    summaryCard
                    ratingGuide

                    ForEach(brief.rubricCriteria) { criterion in
                        RubricCriterionAssessmentCard(
                            definition: criterion,
                            componentCheck: componentCheck(for: criterion.component),
                            rating: ratingBinding(for: criterion.component),
                            evidenceNote: evidenceBinding(for: criterion.component)
                        )
                    }
                }
                .padding(16)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.visible)
            .scrollBounceBehavior(.always, axes: .vertical)
            .scrollDismissesKeyboard(.interactively)
            .background(AppTheme.canvas)
            .navigationTitle("Instructor rubric")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .safeAreaInset(edge: .bottom) {
                saveBar
            }
        }
        .interactiveDismissDisabled()
    }

    private var summaryCard: some View {
        SectionCard {
            Text("INSTRUCTOR-OWNED ASSESSMENT")
                .font(.caption2.weight(.bold))
                .tracking(1)
                .foregroundStyle(AppTheme.teal)

            Text(studentName)
                .font(.title2.bold())
                .foregroundStyle(AppTheme.navy)
                .padding(.top, 5)

            Text("Review the student’s original work, then choose each rating and cite the evidence that informed it.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.top, 5)

            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .stroke(AppTheme.tealSoft, lineWidth: 6)
                    Circle()
                        .trim(from: 0, to: completionFraction)
                        .stroke(AppTheme.teal, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Text("\(assessment.completedCount)")
                        .font(.headline)
                        .foregroundStyle(AppTheme.navy)
                }
                .frame(width: 58, height: 58)
                .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 3) {
                    Text("\(assessment.completedCount) of \(assessment.totalCount) rated")
                        .font(.headline)
                        .foregroundStyle(AppTheme.navy)
                    Text(assessment.isComplete ? "All criteria have an instructor rating." : "You can save and return at any time.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.top, 16)
            .accessibilityElement(children: .combine)
        }
    }

    private var ratingGuide: some View {
        SectionCard {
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
                Label("Rating guide", systemImage: "list.bullet.rectangle.fill")
                    .font(.headline)
                    .foregroundStyle(AppTheme.navy)
            }
            .tint(AppTheme.teal)
        }
    }

    private var saveBar: some View {
        VStack(spacing: 0) {
            Divider()
            Button {
                onSave(assessment)
                dismiss()
            } label: {
                Label(
                    assessment.isComplete ? "Save completed rubric" : "Save rubric progress",
                    systemImage: "checkmark.circle.fill"
                )
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(AppTheme.teal)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .accessibilityIdentifier("save-rubric")
        }
        .background(.regularMaterial)
    }

    private var completionFraction: CGFloat {
        guard assessment.totalCount > 0 else { return 0 }
        return CGFloat(assessment.completedCount) / CGFloat(assessment.totalCount)
    }

    private func componentCheck(for component: ComponentKind) -> ComponentCheck? {
        componentResults.first(where: { $0.kind == component })?.check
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

private struct RubricCriterionAssessmentCard: View {
    let definition: RubricCriterionDefinition
    let componentCheck: ComponentCheck?

    @Binding var rating: RubricRating?
    @Binding var evidenceNote: String

    var body: some View {
        SectionCard {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: componentIcon)
                    .font(.headline)
                    .foregroundStyle(AppTheme.teal)
                    .frame(width: 38, height: 38)
                    .background(AppTheme.tealSoft, in: RoundedRectangle(cornerRadius: 11))

                VStack(alignment: .leading, spacing: 4) {
                    Text(definition.component.label)
                        .font(.headline)
                        .foregroundStyle(AppTheme.navy)
                    Text(definition.expectation)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            if let componentCheck {
                componentStatus(componentCheck)
                    .padding(.top, 14)
            }

            Text("INSTRUCTOR RATING")
                .font(.caption2.weight(.bold))
                .tracking(0.8)
                .foregroundStyle(AppTheme.teal)
                .padding(.top, 16)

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
                    Button("Clear rating", role: .destructive) {
                        rating = nil
                    }
                }
            } label: {
                HStack {
                    Image(systemName: rating == nil ? "circle.dashed" : "checkmark.circle.fill")
                        .foregroundStyle(rating == nil ? Color.secondary : AppTheme.teal)
                    Text(rating?.label ?? "Choose a rating")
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
            .padding(.top, 7)
            .accessibilityLabel("Rating for \(definition.component.label)")
            .accessibilityValue(rating?.label ?? "Not rated")
            .accessibilityIdentifier("rubric-rating-\(definition.component.rawValue)")

            Text("EVIDENCE NOTE")
                .font(.caption2.weight(.bold))
                .tracking(0.8)
                .foregroundStyle(AppTheme.teal)
                .padding(.top, 16)

            TextField(
                "Cite a passage, test result, demonstration, or conversation.",
                text: $evidenceNote,
                axis: .vertical
            )
            .lineLimit(3...6)
            .textFieldStyle(.roundedBorder)
            .padding(.top, 7)
            .accessibilityLabel("Evidence note for \(definition.component.label)")
            .accessibilityIdentifier("rubric-note-\(definition.component.rawValue)")

            Label(
                "The component status above provides context only. It never selects or lowers this rating.",
                systemImage: "person.badge.key.fill"
            )
            .font(.caption)
            .foregroundStyle(.secondary)
            .padding(.top, 12)
        }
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
            ("Component check: evidence found", "checkmark.circle.fill", AppTheme.teal, AppTheme.tealSoft)
        case .needsInstructorCheck:
            ("Component check: verify format", "eye.circle.fill", Color.orange, AppTheme.goldSoft)
        case .notDetected:
            ("Component check: evidence not detected", "questionmark.circle.fill", AppTheme.coral, AppTheme.coralSoft)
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
