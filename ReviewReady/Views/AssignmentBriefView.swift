import SwiftUI

struct AssignmentBriefView: View {
    @Environment(\.dismiss) private var dismiss

    let brief: AssignmentBrief

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    overviewCard
                    learningGoalsCard
                    taskCard
                    submissionRequirementsCard
                    rubricCard
                }
                .padding(16)
                .padding(.bottom, 40)
            }
            .scrollIndicators(.visible)
            .scrollBounceBehavior(.always, axes: .vertical)
            .background(AppTheme.canvas)
            .navigationTitle("Assignment & rubric")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private var overviewCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(brief.sessionTitle.uppercased())
                .font(.caption.weight(.bold))
                .tracking(1.1)
                .foregroundStyle(AppTheme.gold)
            Text(brief.assignmentTitle)
                .font(.title2.bold())
            Text(brief.overview)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.82))
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(
            LinearGradient(
                colors: [AppTheme.navy, Color(red: 0.08, green: 0.32, blue: 0.36)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 24)
        )
    }

    private var learningGoalsCard: some View {
        SectionCard {
            Label("Learning goals", systemImage: "target")
                .font(.headline)
                .foregroundStyle(AppTheme.navy)

            ForEach(brief.learningGoals, id: \.self) { goal in
                Label(goal, systemImage: "checkmark.circle.fill")
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                    .symbolRenderingMode(.hierarchical)
                    .padding(.top, 10)
            }
        }
    }

    private var taskCard: some View {
        SectionCard {
            Label("Student task", systemImage: "wrench.and.screwdriver.fill")
                .font(.headline)
                .foregroundStyle(AppTheme.navy)

            Text(brief.studentTask)
                .font(.subheadline)
                .padding(.top, 8)

            Text("KEY CONCEPTS")
                .font(.caption2.weight(.bold))
                .tracking(0.8)
                .foregroundStyle(AppTheme.teal)
                .padding(.top, 14)

            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: 132), spacing: 8)],
                alignment: .leading,
                spacing: 8
            ) {
                ForEach(brief.keyConcepts, id: \.self) { concept in
                    Text(concept)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppTheme.navy)
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 8)
                        .background(AppTheme.tealSoft, in: Capsule())
                }
            }
            .padding(.top, 8)
        }
    }

    private var submissionRequirementsCard: some View {
        SectionCard {
            Label("What to submit", systemImage: "checklist")
                .font(.headline)
                .foregroundStyle(AppTheme.navy)

            Text("The component check only confirms that evidence is available. It does not assign a rubric rating.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.top, 5)

            ForEach(brief.rubricCriteria) { criterion in
                HStack(spacing: 10) {
                    Image(systemName: componentIcon(for: criterion.component))
                        .foregroundStyle(AppTheme.teal)
                        .frame(width: 24)
                    Text(criterion.component.label)
                        .font(.subheadline)
                }
                .padding(.top, 10)
            }
        }
    }

    private var rubricCard: some View {
        SectionCard {
            Label("How the work is reviewed", systemImage: "list.bullet.clipboard.fill")
                .font(.headline)
                .foregroundStyle(AppTheme.navy)

            Text("The instructor reviews the original work and chooses every rating.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.top, 5)

            ForEach(Array(brief.rubricCriteria.enumerated()), id: \.element.id) { index, criterion in
                VStack(alignment: .leading, spacing: 5) {
                    HStack(alignment: .top, spacing: 9) {
                        Text("\(index + 1)")
                            .font(.caption.bold())
                            .foregroundStyle(.white)
                            .frame(width: 24, height: 24)
                            .background(AppTheme.teal, in: Circle())
                        Text(criterion.component.label)
                            .font(.subheadline.weight(.semibold))
                    }
                    Text(criterion.expectation)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(.leading, 33)
                }
                .padding(.top, 14)
            }

            Divider().padding(.vertical, 14)

            Text("RATING SCALE")
                .font(.caption2.weight(.bold))
                .tracking(0.8)
                .foregroundStyle(AppTheme.teal)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(RubricRating.allCases) { rating in
                    Text(rating.label)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppTheme.navy)
                        .frame(maxWidth: .infinity, minHeight: 34)
                        .padding(.horizontal, 6)
                        .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 10))
                }
            }
            .padding(.top, 8)

            Label(
                "Evidence not located is a separate workflow status—not a low rubric rating.",
                systemImage: "info.circle.fill"
            )
            .font(.caption)
            .foregroundStyle(.secondary)
            .padding(.top, 12)
        }
    }

    private func componentIcon(for component: ComponentKind) -> String {
        switch component {
        case .question: "questionmark.circle.fill"
        case .design: "pencil.and.ruler.fill"
        case .codeOrBuild: "chevron.left.forwardslash.chevron.right"
        case .evidence: "chart.bar.doc.horizontal.fill"
        case .reflection: "quote.bubble.fill"
        }
    }
}
