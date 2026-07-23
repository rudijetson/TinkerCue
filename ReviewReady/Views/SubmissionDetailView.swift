import SwiftUI

struct SubmissionDetailView: View {
    @Environment(ReviewStore.self) private var store

    let item: TriagedSubmission
    let onOpenStudentExperience: (UUID) -> Void

    @State private var note = ""
    @State private var decisionState: DecisionState = .pending
    @State private var rubricAssessment = RubricAssessment()
    @State private var showingAssignmentBrief = false
    @State private var showingSubmissionViewer = false
    @State private var showingFeedbackPreview = false
    @State private var showingResolutionSheet = false

    private var decision: InstructorDecision {
        store.decision(for: item.id)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                studentHeader
                assignmentBriefSection
                submissionSourceSection
                if item.submission.timing == .notSubmitted {
                    SectionCard {
                        ContentUnavailableView(
                            "No answers to score",
                            systemImage: "doc.badge.ellipsis",
                            description: Text("Check the cloud platform and follow up with the student before starting the rubric.")
                        )
                    }
                } else {
                    ComponentReviewWorkspace(
                        brief: store.assignmentBrief,
                        submission: item.submission,
                        assessment: $rubricAssessment
                    ) {
                        store.updateRubricAssessment(for: item.id, assessment: rubricAssessment)
                    }
                }
                attentionSection
                feedbackSection
                studentAgencySection
            }
            .padding(16)
            .padding(.bottom, 110)
        }
        .scrollIndicators(.visible)
        .scrollBounceBehavior(.always, axes: .vertical)
        .scrollDismissesKeyboard(.interactively)
        .background(AppTheme.canvas)
        .navigationTitle("Review write-up")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .onAppear {
            loadInstructorWork()
        }
        .onChange(of: item.id) { _, _ in
            loadInstructorWork()
        }
        .sheet(isPresented: $showingSubmissionViewer) {
            StudentSubmissionViewer(
                submission: item.submission,
                attachment: submissionAttachment
            )
        }
        .sheet(isPresented: $showingAssignmentBrief) {
            AssignmentBriefView(brief: store.assignmentBrief)
        }
        .sheet(isPresented: $showingFeedbackPreview) {
            TeacherFeedbackPreviewView(
                submission: item.submission,
                onOpenStudentExperience: onOpenStudentExperience
            )
        }
        .sheet(isPresented: $showingResolutionSheet) {
            ResolveStudentResponseSheet(
                submissionID: item.id,
                studentName: item.submission.student.displayName
            )
        }
    }

    private func loadInstructorWork() {
        let saved = store.decision(for: item.id)
        note = saved.note
        decisionState = saved.state
        rubricAssessment = saved.rubricAssessment
    }

    private var assignmentBriefSection: some View {
        SectionCard {
            Label("Session and expectations", systemImage: "book.pages.fill")
                .font(.headline)
                .foregroundStyle(AppTheme.navy)

            Text(store.assignmentBrief.sessionTitle)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AppTheme.teal)
                .padding(.top, 6)

            Text(store.assignmentBrief.overview)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.top, 4)

            HStack(spacing: 14) {
                Label("\(store.assignmentBrief.rubricCriteria.count) criteria", systemImage: "list.bullet.clipboard.fill")
                Label("\(store.assignmentBrief.keyConcepts.count) concepts", systemImage: "lightbulb.fill")
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(AppTheme.navy)
            .padding(.top, 12)

            Button {
                showingAssignmentBrief = true
            } label: {
                Label("View session and rubric", systemImage: "arrow.up.right.square")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .tint(AppTheme.teal)
            .padding(.top, 14)
            .accessibilityIdentifier("assignment-brief-button")
        }
    }

    private var submissionAttachment: DemoSubmissionAttachment {
        let uploadedFilename = store.lastUploadReceipt?.submissionID == item.id
            ? store.lastUploadReceipt?.filename
            : nil
        return DemoSubmissionAttachment(
            submission: item.submission,
            uploadedFilename: uploadedFilename
        )
    }

    private var submissionSourceSection: some View {
        SectionCard {
            Label("Student submission", systemImage: "doc.text.magnifyingglass")
                .font(.headline)
                .foregroundStyle(AppTheme.navy)

            Text("Read the student’s work before acting on any automated suggestion.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.top, 4)

            if item.submission.timing == .notSubmitted {
                Label("No file is linked to this roster entry.", systemImage: "doc.badge.ellipsis")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.coral)
                    .padding(.top, 14)
            } else {
                HStack(spacing: 12) {
                    Image(systemName: submissionAttachment.icon)
                        .font(.title2)
                        .foregroundStyle(AppTheme.teal)
                        .frame(width: 44, height: 44)
                        .background(AppTheme.tealSoft, in: RoundedRectangle(cornerRadius: 12))

                    VStack(alignment: .leading, spacing: 3) {
                        Text(submissionAttachment.filename)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AppTheme.navy)
                            .lineLimit(2)
                        Text("\(submissionAttachment.formatLabel) · Fictional demo file")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.top, 14)

                Button {
                    showingSubmissionViewer = true
                } label: {
                    Label("Open complete submission", systemImage: "arrow.up.right.square")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.teal)
                .padding(.top, 14)
                .accessibilityIdentifier("open-complete-submission")
            }
        }
    }

    private var studentHeader: some View {
        SectionCard {
            HStack(alignment: .top, spacing: 14) {
                InitialsAvatar(initials: item.submission.student.displayName.initialsForAvatar, size: 56)

                VStack(alignment: .leading, spacing: 5) {
                    Text(item.submission.student.displayName)
                        .font(.title2.bold())
                        .foregroundStyle(AppTheme.navy)
                    Text("Age \(item.submission.student.age) · \(item.submission.assignmentTitle)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    PriorityBadge(priority: item.priority)
                        .padding(.top, 3)
                }
            }

            if !item.submission.student.supportPreferences.isEmpty {
                Divider().padding(.vertical, 10)
                Label("Student-selected supports", systemImage: "person.crop.circle.badge.checkmark")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.teal)
                ForEach(item.submission.student.supportPreferences, id: \.self) { preference in
                    Text("• \(preference)")
                        .font(.subheadline)
                        .padding(.top, 2)
                }
                Text("These preferences are shown to help with feedback. They never affect priority.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)
            }
        }
    }

    @ViewBuilder
    private var attentionSection: some View {
        SectionCard {
            Label("Why the app prioritized this", systemImage: "sparkles.rectangle.stack")
                .font(.headline)
                .foregroundStyle(AppTheme.navy)

            Text("These are suggested checks based on visible evidence. Open the student submission above to verify them; they are not grades.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.top, 4)

            if item.flags.isEmpty {
                Label("No suggested checks", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(AppTheme.teal)
                    .font(.subheadline.weight(.semibold))
                    .padding(.top, 14)
            } else {
                ForEach(item.flags) { flag in
                    FlagExplanationRow(flag: flag)
                }
            }
        }
    }

    private var feedbackSection: some View {
        SectionCard {
            Label("Finish and share feedback", systemImage: "text.bubble.fill")
                .font(.headline)
                .foregroundStyle(AppTheme.navy)

            Text("Choose the next-session decision, write the student-facing message, then preview the exact copy before publishing.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.top, 5)

            Text("INSTRUCTOR DECISION")
                .font(.caption2.weight(.bold))
                .tracking(0.8)
                .foregroundStyle(AppTheme.teal)
                .padding(.top, 16)

            Picker("Instructor decision", selection: $decisionState) {
                Text("Ready").tag(DecisionState.ready)
                Text("Follow-up").tag(DecisionState.followUp)
            }
            .pickerStyle(.segmented)
            .padding(.top, 7)
            .accessibilityIdentifier("feedback-decision")

            Text("STUDENT-FACING MESSAGE")
                .font(.caption2.weight(.bold))
                .tracking(0.8)
                .foregroundStyle(AppTheme.teal)
                .padding(.top, 16)

            TextEditor(text: $note)
                .frame(minHeight: 110)
                .padding(8)
                .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 12))
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.primary.opacity(0.12))
                }
                .padding(.vertical, 12)
                .accessibilityLabel("Instructor feedback and planning note")

            publicationStatus

            HStack(spacing: 10) {
                Button {
                    saveInstructorDraft()
                } label: {
                    Label("Save draft", systemImage: "square.and.arrow.down.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(AppTheme.navy)
                .accessibilityIdentifier("save-feedback-draft")

                Button {
                    saveInstructorDraft()
                    showingFeedbackPreview = true
                } label: {
                    Label("Preview & publish", systemImage: "eye.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.teal)
                .disabled(!canPreviewFeedback)
                .accessibilityIdentifier("preview-feedback")
            }
            .padding(.top, 14)
        }
    }

    @ViewBuilder
    private var publicationStatus: some View {
        if let published = decision.publishedFeedback {
            let localChanges = published.decisionState != decisionState
                || published.message != normalizedNote
                || published.rubricAssessment != rubricAssessment

            Label(
                localChanges ? "Published copy remains unchanged until you republish" : "Published to student",
                systemImage: localChanges ? "lock.fill" : "checkmark.seal.fill"
            )
            .font(.caption.weight(.semibold))
            .foregroundStyle(localChanges ? Color.orange : AppTheme.teal)
        } else {
            Label("Drafts are private until you publish", systemImage: "lock.fill")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
        }
    }

    private var normalizedNote: String {
        note.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var canPreviewFeedback: Bool {
        decisionState != .pending && !normalizedNote.isEmpty
    }

    private func saveInstructorDraft() {
        store.updateRubricAssessment(for: item.id, assessment: rubricAssessment)
        store.updateDecision(for: item.id, state: decisionState, note: normalizedNote)
    }

    private var studentAgencySection: some View {
        SectionCard {
            Label("Student voice", systemImage: "bubble.left.and.bubble.right.fill")
                .font(.headline)
                .foregroundStyle(AppTheme.navy)

            Text("The student can acknowledge published feedback, add context, ask a question, or challenge the decision. Instructors cannot create a response on a student’s behalf.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.vertical, 6)

            if decision.publishedFeedback == nil {
                Label("Student response opens after feedback is published.", systemImage: "lock.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .padding(.top, 8)
            } else {
                studentResponseStatus
            }
        }
    }

    @ViewBuilder
    private var studentResponseStatus: some View {
        switch decision.challenge {
        case .none:
            Label("No student response yet", systemImage: "tray")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.top, 8)

        case .acknowledged:
            Label("Student marked the feedback as understood", systemImage: "checkmark.seal.fill")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AppTheme.teal)
                .padding(.top, 8)

        case let .submitted(note):
            Text("“\(note)”")
                .font(.subheadline)
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppTheme.goldSoft, in: RoundedRectangle(cornerRadius: 12))
                .padding(.top, 8)

            Button("Resolve with the student", systemImage: "bubble.left.and.checkmark.fill") {
                showingResolutionSheet = true
            }
            .buttonStyle(.bordered)
            .tint(AppTheme.teal)
            .padding(.top, 10)

        case let .resolved(originalNote, resolution):
            Text("Student: “\(originalNote)”")
                .font(.subheadline)
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppTheme.goldSoft, in: RoundedRectangle(cornerRadius: 12))
                .padding(.top, 8)

            Text("Resolution: \(resolution)")
                .font(.subheadline)
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppTheme.tealSoft, in: RoundedRectangle(cornerRadius: 12))
                .padding(.top, 8)
        }
    }
}

private struct FlagExplanationRow: View {
    let flag: ReviewFlag

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                Image(systemName: flag.priority.icon)
                    .foregroundStyle(flag.priority.color)
                VStack(alignment: .leading, spacing: 3) {
                    Text(flag.title)
                        .font(.subheadline.weight(.semibold))
                    Text(flag.source.teacherFacingLabel)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
            }
            Text(flag.explanation)
                .font(.subheadline)

            VStack(alignment: .leading, spacing: 5) {
                Text("WHAT THE APP NOTICED")
                    .font(.caption2.weight(.bold))
                    .tracking(0.8)
                    .foregroundStyle(AppTheme.teal)
                Text(flag.evidence)
                    .font(.subheadline)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 12))

            Label("Suggested next step", systemImage: "person.fill.checkmark")
                .font(.caption.weight(.bold))
                .foregroundStyle(AppTheme.navy)
            Text(flag.suggestedNextStep)
                .font(.subheadline)

            Label("Suggestion only — the instructor decides", systemImage: "person.badge.key.fill")
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppTheme.teal)
        }
        .padding(.top, 14)
        .accessibilityElement(children: .combine)
    }
}

private extension FlagSource {
    var teacherFacingLabel: String {
        switch self {
        case .roster: "Student match"
        case .timing: "Submission status"
        case .completeness: "Required component"
        case .concept: "Student explanation"
        }
    }
}

private extension ReviewFlag {
    var suggestedNextStep: String {
        switch source {
        case .roster:
            "Compare the name on the submission with the roster before reviewing the work."
        case .timing:
            title.localizedCaseInsensitiveContains("after")
                ? "Review the work normally. Use the timestamp only for planning or follow-up."
                : "Check the cloud platform and contact the student before concluding that no work was submitted."
        case .completeness:
            "Open the complete submission and confirm whether the component appears in another format or under a different heading."
        case .concept:
            "Compare the cited passage with the student’s test evidence. Ask the student to explain it if the difference still matters."
        }
    }
}

private extension String {
    var initialsForAvatar: String {
        split(separator: " ")
            .prefix(2)
            .compactMap(\.first)
            .map(String.init)
            .joined()
    }
}
