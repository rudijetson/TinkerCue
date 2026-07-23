import SwiftUI

struct TeacherFeedbackPreviewView: View {
    @Environment(ReviewStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    let submission: LabSubmission
    let onOpenStudentExperience: (UUID) -> Void

    @State private var showingPublishConfirmation = false

    private var decision: InstructorDecision {
        store.decision(for: submission.id)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    previewStatusCard

                    FeedbackContentView(
                        studentName: submission.student.displayName,
                        assignmentTitle: submission.assignmentTitle,
                        decisionState: decision.state,
                        message: decision.normalizedFeedbackNote,
                        rubricAssessment: decision.rubricAssessment,
                        brief: store.assignmentBrief
                    )

                    SectionCard {
                        Label("What the student will not see", systemImage: "eye.slash.fill")
                            .font(.headline)
                            .foregroundStyle(AppTheme.navy)

                        Text("Automated flags, queue priority, support preferences, and private instructor evidence notes remain in the instructor workspace.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .padding(.top, 5)
                    }
                }
                .frame(maxWidth: 850)
                .padding(16)
                .padding(.bottom, 120)
                .frame(maxWidth: .infinity)
            }
            .scrollIndicators(.visible)
            .background(AppTheme.canvas)
            .navigationTitle("Feedback preview")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .safeAreaInset(edge: .bottom) {
                actionBar
            }
            .confirmationDialog(
                decision.publishedFeedback == nil ? "Publish this feedback?" : "Publish this updated feedback?",
                isPresented: $showingPublishConfirmation,
                titleVisibility: .visible
            ) {
                Button(decision.publishedFeedback == nil ? "Publish to student" : "Publish updated feedback") {
                    store.publishFeedback(for: submission.id)
                }
                Button("Keep as draft", role: .cancel) {}
            } message: {
                Text("The student will be able to read this exact message and respond. The instructor can publish a revised copy later.")
            }
        }
    }

    private var previewStatusCard: some View {
        SectionCard {
            if let published = decision.publishedFeedback {
                Label(
                    decision.hasUnpublishedChanges ? "Updated draft · Not yet shared" : "Published feedback",
                    systemImage: decision.hasUnpublishedChanges ? "pencil.and.list.clipboard" : "checkmark.seal.fill"
                )
                .font(.title3.bold())
                .foregroundStyle(decision.hasUnpublishedChanges ? Color.orange : AppTheme.teal)

                Text(
                    decision.hasUnpublishedChanges
                        ? "The student still sees the copy published \(published.publishedAt.formatted(date: .abbreviated, time: .shortened))."
                        : "This is the exact copy the student can see."
                )
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.top, 5)
            } else {
                Label("Student preview · Not yet shared", systemImage: "person.crop.rectangle.badge.eye")
                    .font(.title3.bold())
                    .foregroundStyle(AppTheme.navy)

                Text("Review the wording and rubric summary below. Nothing is visible to the student until you publish it.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.top, 5)
            }

            Label("Written and controlled by \(store.selectedInstructor.name)", systemImage: "person.badge.key.fill")
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppTheme.teal)
                .padding(.top, 12)
        }
    }

    private var actionBar: some View {
        VStack(spacing: 10) {
            Divider()

            HStack(spacing: 10) {
                Button {
                    showingPublishConfirmation = true
                } label: {
                    Label(
                        decision.publishedFeedback == nil ? "Publish to student" : "Publish updated copy",
                        systemImage: "paperplane.fill"
                    )
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.teal)
                .disabled(!decision.canPublishFeedback || !decision.hasUnpublishedChanges)
                .accessibilityIdentifier("publish-feedback")

                if decision.publishedFeedback != nil {
                    Button {
                        dismiss()
                        onOpenStudentExperience(submission.student.id)
                    } label: {
                        Label("Open student view", systemImage: "person.crop.circle")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .tint(AppTheme.navy)
                    .accessibilityIdentifier("open-published-student-view")
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 10)
        }
        .background(.regularMaterial)
    }
}

struct StudentFeedbackView: View {
    @Environment(ReviewStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    let submission: LabSubmission

    @State private var showingQuestionSheet = false

    private var decision: InstructorDecision {
        store.decision(for: submission.id)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    if let published = decision.publishedFeedback {
                        publishedHeader(published)

                        FeedbackContentView(
                            studentName: submission.student.displayName,
                            assignmentTitle: submission.assignmentTitle,
                            decisionState: published.decisionState,
                            message: published.message,
                            rubricAssessment: published.rubricAssessment,
                            brief: store.assignmentBrief
                        )

                        studentResponseCard
                    } else {
                        ContentUnavailableView(
                            "No feedback published",
                            systemImage: "tray",
                            description: Text("Your instructor’s drafts are private until they choose to publish them.")
                        )
                        .padding(.top, 80)
                    }
                }
                .frame(maxWidth: 850)
                .padding(16)
                .padding(.bottom, 40)
                .frame(maxWidth: .infinity)
            }
            .scrollIndicators(.visible)
            .background(AppTheme.canvas)
            .navigationTitle("Instructor feedback")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .sheet(isPresented: $showingQuestionSheet) {
                StudentQuestionSheet(
                    submissionID: submission.id,
                    studentName: submission.student.displayName
                )
            }
        }
    }

    private func publishedHeader(_ published: PublishedFeedback) -> some View {
        SectionCard {
            Text("PUBLISHED INSTRUCTOR FEEDBACK")
                .font(.caption2.weight(.bold))
                .tracking(1)
                .foregroundStyle(AppTheme.teal)

            Label("Shared by \(published.instructorName)", systemImage: "person.crop.circle.badge.checkmark")
                .font(.title3.bold())
                .foregroundStyle(AppTheme.navy)
                .padding(.top, 6)

            Text(published.publishedAt, format: .dateTime.month().day().hour().minute())
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.top, 4)

            Text("Automated flags are not part of this message. Your instructor reviewed and chose what to share.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.top, 10)
        }
    }

    private var studentResponseCard: some View {
        SectionCard {
            Label("Your voice", systemImage: "bubble.left.and.bubble.right.fill")
                .font(.headline)
                .foregroundStyle(AppTheme.navy)

            Text("You can acknowledge this feedback or ask a question, add context, or challenge the decision.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.top, 5)

            switch decision.challenge {
            case .none:
                VStack(spacing: 10) {
                    Button {
                        store.acknowledgeFeedback(for: submission.id)
                    } label: {
                        Label("I understand this feedback", systemImage: "checkmark.circle.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(AppTheme.teal)
                    .accessibilityIdentifier("acknowledge-feedback")

                    Button {
                        showingQuestionSheet = true
                    } label: {
                        Label("Ask a question or challenge this", systemImage: "bubble.left.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .tint(AppTheme.navy)
                    .accessibilityIdentifier("challenge-feedback")
                }
                .padding(.top, 14)

            case .acknowledged:
                Label("You marked this feedback as understood.", systemImage: "checkmark.seal.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.teal)
                    .padding(.top, 14)

            case let .submitted(note):
                responseQuote(note)
                Label("Your instructor will review this before closing the conversation.", systemImage: "clock.fill")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.top, 10)

            case let .resolved(originalNote, resolution):
                responseQuote(originalNote)
                Label("Your instructor marked the conversation resolved.", systemImage: "checkmark.seal.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AppTheme.teal)
                    .padding(.top, 10)
                Text(resolution)
                    .font(.subheadline)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(AppTheme.tealSoft, in: RoundedRectangle(cornerRadius: 12))
                    .padding(.top, 8)
            }
        }
    }

    private func responseQuote(_ note: String) -> some View {
        Text("“\(note)”")
            .font(.subheadline)
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppTheme.goldSoft, in: RoundedRectangle(cornerRadius: 12))
            .padding(.top, 12)
    }
}

struct ResolveStudentResponseSheet: View {
    @Environment(ReviewStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    let submissionID: UUID
    let studentName: String

    @State private var resolution = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Resolution shared with \(studentName)") {
                    TextEditor(text: $resolution)
                        .frame(minHeight: 140)
                        .accessibilityLabel("Resolution note")
                }

                Section {
                    Text("Preserve the student’s original response. This note records how the instructor followed up.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Resolve response")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save resolution") {
                        store.resolveChallenge(for: submissionID, note: resolution)
                        dismiss()
                    }
                    .disabled(resolution.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

private struct FeedbackContentView: View {
    let studentName: String
    let assignmentTitle: String
    let decisionState: DecisionState
    let message: String
    let rubricAssessment: RubricAssessment
    let brief: AssignmentBrief

    private var ratedCriteria: [RubricCriterionDefinition] {
        brief.rubricCriteria.filter {
            rubricAssessment.criterion(for: $0.component).rating != nil
        }
    }

    var body: some View {
        SectionCard {
            Text(assignmentTitle)
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppTheme.teal)

            Text("Feedback for \(studentName)")
                .font(.title2.bold())
                .foregroundStyle(AppTheme.navy)
                .padding(.top, 5)

            Label(decisionState.label, systemImage: decisionIcon)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(decisionState == .followUp ? Color.orange : AppTheme.teal)
                .padding(.top, 12)

            Divider().padding(.vertical, 14)

            Text(message)
                .font(.body)
                .lineSpacing(4)
                .textSelection(.enabled)
        }

        SectionCard {
            Label("Rubric summary", systemImage: "list.bullet.clipboard.fill")
                .font(.headline)
                .foregroundStyle(AppTheme.navy)

            Text("\(ratedCriteria.count) of \(brief.rubricCriteria.count) components have an instructor score in this copy.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.top, 5)

            if ratedCriteria.isEmpty {
                Text("No rubric scores are included yet.")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .padding(.top, 14)
            } else {
                ForEach(ratedCriteria) { criterion in
                    let score = rubricAssessment.criterion(for: criterion.component)

                    VStack(alignment: .leading, spacing: 6) {
                        HStack(alignment: .firstTextBaseline) {
                            Text(criterion.component.label)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(AppTheme.navy)
                            Spacer()
                            Text(score.rating?.label ?? "Not scored")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(AppTheme.teal)
                                .multilineTextAlignment(.trailing)
                        }

                        if !score.evidenceNote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            Text(score.evidenceNote)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.top, 14)
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    private var decisionIcon: String {
        switch decisionState {
        case .pending: "clock.fill"
        case .ready: "checkmark.circle.fill"
        case .followUp: "person.crop.circle.badge.questionmark"
        }
    }
}

private struct StudentQuestionSheet: View {
    @Environment(ReviewStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    let submissionID: UUID
    let studentName: String

    @State private var response = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Your message") {
                    TextEditor(text: $response)
                        .frame(minHeight: 160)
                        .accessibilityLabel("Question or challenge from \(studentName)")
                }

                Section {
                    Text("Your words stay attached to this feedback. Your instructor must review the message; it does not automatically change a score or decision.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Respond to feedback")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Send") {
                        store.updateChallenge(
                            for: submissionID,
                            note: response.trimmingCharacters(in: .whitespacesAndNewlines)
                        )
                        dismiss()
                    }
                    .disabled(response.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}
