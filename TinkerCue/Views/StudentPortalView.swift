import SwiftUI

struct StudentPortalView: View {
    @Environment(ReviewStore.self) private var store

    let initialStudentID: UUID?
    let onOpenTeacherQueue: () -> Void
    let onExitExperience: () -> Void

    @State private var selectedStudentID: UUID?
    @State private var selectedFormat: DemoUploadFormat = .document
    @State private var reflection = "We tested three distances and adjusted the sensor threshold after each run. The robot stopped more consistently on our final test."
    @State private var hasAttachedSample = false
    @State private var receipt: DemoUploadReceipt?
    @State private var showingAssignmentBrief = false
    @State private var showingFeedback = false

    private var selectedStudent: Student? {
        store.submissions.first(where: { $0.student.id == selectedStudentID })?.student
    }

    private var selectedSubmission: LabSubmission? {
        store.submissions.first(where: { $0.student.id == selectedStudentID })
    }

    var body: some View {
        NavigationStack {
            ScrollView(.vertical, showsIndicators: true) {
                VStack(spacing: 16) {
                    studentHeader
                    feedbackStatusCard
                    journeySteps
                    assignmentCard
                    formatCard
                    reflectionCard
                    submitSection
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 110)
            }
            .scrollIndicators(.visible)
            .scrollBounceBehavior(.always, axes: .vertical)
            .scrollDismissesKeyboard(.interactively)
            .background(AppTheme.canvas)
            .navigationTitle("Student portal")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Experiences", systemImage: "chevron.left") {
                        onExitExperience()
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    studentMenu
                }
            }
            .onAppear(perform: selectDefaultStudentIfNeeded)
            .onChange(of: store.selectedInstructor) { _, _ in
                selectedStudentID = nil
                receipt = nil
                hasAttachedSample = false
                selectDefaultStudentIfNeeded()
            }
            .onChange(of: selectedStudentID) { _, _ in
                receipt = nil
                hasAttachedSample = false
                showingFeedback = false
            }
            .sheet(isPresented: $showingAssignmentBrief) {
                AssignmentBriefView(brief: store.assignmentBrief)
            }
            .sheet(isPresented: $showingFeedback) {
                if let selectedSubmission {
                    StudentFeedbackView(submission: selectedSubmission)
                }
            }
        }
    }

    private var studentHeader: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("STUDENT EXPERIENCE · DEMO")
                        .font(.caption.weight(.bold))
                        .tracking(1.2)
                        .foregroundStyle(AppTheme.gold)
                    Text("Share your lab work")
                        .font(.title2.bold())
                }
                Spacer()
                Image(systemName: "robotic.vacuum.fill")
                    .font(.title2)
                    .foregroundStyle(.white.opacity(0.85))
            }

            Text("Welcome, \(selectedStudent?.displayName.components(separatedBy: " ").first ?? "student"). Choose the format that works for you—documents, audio, video, and photos are all accepted.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.82))

            Label(
                "Demo cohort: \(store.selectedInstructor.name)",
                systemImage: "person.3.fill"
            )
            .font(.caption.weight(.semibold))
            .foregroundStyle(.white.opacity(0.8))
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

    private var journeySteps: some View {
        HStack(spacing: 6) {
            JourneyStep(number: 1, label: "Choose", isActive: true)
            connector
            JourneyStep(number: 2, label: "Describe", isActive: hasAttachedSample)
            connector
            JourneyStep(number: 3, label: "Submit", isActive: receipt != nil)
        }
        .padding(.horizontal, 4)
        .accessibilityElement(children: .contain)
    }

    private var feedbackStatusCard: some View {
        SectionCard {
            if let published = selectedSubmission.flatMap({ store.decision(for: $0.id).publishedFeedback }) {
                Text("NEW FROM YOUR INSTRUCTOR")
                    .font(.caption2.weight(.bold))
                    .tracking(1)
                    .foregroundStyle(AppTheme.teal)

                Label("Feedback is ready", systemImage: "text.bubble.fill")
                    .font(.title3.bold())
                    .foregroundStyle(AppTheme.navy)
                    .padding(.top, 6)

                Text("Published by \(published.instructorName) · \(published.publishedAt.formatted(date: .abbreviated, time: .shortened))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)

                Text(published.message)
                    .font(.subheadline)
                    .lineLimit(2)
                    .padding(.top, 10)

                Button {
                    showingFeedback = true
                } label: {
                    Label("View instructor feedback", systemImage: "arrow.right.circle.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.teal)
                .padding(.top, 14)
                .accessibilityIdentifier("view-published-feedback")
            } else {
                Label("No feedback published yet", systemImage: "tray")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.navy)

                Text("Instructor drafts remain private. Published feedback will appear here.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)
            }
        }
    }

    private var connector: some View {
        Rectangle()
            .fill(Color.secondary.opacity(0.22))
            .frame(height: 2)
    }

    private var assignmentCard: some View {
        SectionCard {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("DUE THIS WEEK")
                        .font(.caption2.weight(.bold))
                        .tracking(1)
                        .foregroundStyle(AppTheme.teal)
                    Text(selectedSubmission?.assignmentTitle ?? "Obstacle-Avoidance Lab")
                        .font(.title3.bold())
                        .foregroundStyle(AppTheme.navy)
                    Text("Show what you tried, what happened, and what you would change next.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                SubmissionStatusPill(timing: selectedSubmission?.timing ?? .notSubmitted)
            }

            Divider().padding(.vertical, 14)

            Text("Include these five parts")
                .font(.subheadline.weight(.semibold))
            ForEach(ComponentKind.allCases, id: \.self) { component in
                Label(component.label, systemImage: "circle")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.top, 8)
            }

            Button {
                showingAssignmentBrief = true
            } label: {
                Label("View session and rubric", systemImage: "book.pages.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .tint(AppTheme.teal)
            .padding(.top, 14)
            .accessibilityIdentifier("student-assignment-brief-button")
        }
    }

    private var formatCard: some View {
        SectionCard {
            Label("1. Choose an upload format", systemImage: "square.and.arrow.up")
                .font(.headline)
                .foregroundStyle(AppTheme.navy)
            Text("Different formats are equally valid. The instructor will confirm anything the automated check cannot read.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.top, 5)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(DemoUploadFormat.allCases) { format in
                    Button {
                        selectedFormat = format
                        hasAttachedSample = false
                        receipt = nil
                    } label: {
                        Label(format.label, systemImage: format.icon)
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .foregroundStyle(selectedFormat == format ? .white : AppTheme.navy)
                            .background(
                                selectedFormat == format ? AppTheme.teal : Color(.systemBackground),
                                in: RoundedRectangle(cornerRadius: 13)
                            )
                    }
                    .accessibilityAddTraits(selectedFormat == format ? .isSelected : [])
                }
            }
            .padding(.top, 14)

            Button {
                hasAttachedSample = true
                receipt = nil
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: hasAttachedSample ? "checkmark.circle.fill" : "plus.circle.fill")
                        .font(.title3)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(hasAttachedSample ? selectedFormat.sampleFilename : "Choose a sample file")
                            .font(.subheadline.weight(.semibold))
                        Text(hasAttachedSample ? "Ready to submit" : "Simulates selecting a file on this device")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                .foregroundStyle(hasAttachedSample ? AppTheme.teal : AppTheme.navy)
                .padding(15)
                .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 14))
                .overlay {
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(
                            hasAttachedSample ? AppTheme.teal : Color.secondary.opacity(0.45),
                            style: StrokeStyle(lineWidth: 1.5, dash: hasAttachedSample ? [] : [6])
                        )
                }
            }
            .padding(.top, 12)
        }
    }

    private var reflectionCard: some View {
        SectionCard {
            Label("2. Add context", systemImage: "text.bubble.fill")
                .font(.headline)
                .foregroundStyle(AppTheme.navy)
            Text("Tell your instructor where to look and what you want them to know.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.top, 5)

            TextEditor(text: $reflection)
                .frame(minHeight: 130)
                .padding(8)
                .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 12))
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.primary.opacity(0.12))
                }
                .padding(.top, 12)
                .accessibilityLabel("Message to your instructor")

            Label("Only your program instructors can see this demo submission.", systemImage: "lock.fill")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.top, 10)
        }
    }

    @ViewBuilder
    private var submitSection: some View {
        if let receipt {
            VStack(alignment: .leading, spacing: 11) {
                Label("Submission received", systemImage: "checkmark.seal.fill")
                    .font(.title3.bold())
                    .foregroundStyle(AppTheme.teal)
                Text("\(receipt.filename) was added to \(store.selectedInstructor.name)’s queue as “\(receipt.queueLabel).”")
                    .font(.subheadline)
                Text(receipt.submittedAt, format: .dateTime.month().day().hour().minute())
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Button {
                    onOpenTeacherQueue()
                } label: {
                    Label("See the teacher experience", systemImage: "arrow.right.circle.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.teal)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(18)
            .background(AppTheme.tealSoft, in: RoundedRectangle(cornerRadius: 20))
        } else {
            Button {
                guard let selectedStudentID else { return }
                receipt = store.submitDemoUpload(
                    for: selectedStudentID,
                    format: selectedFormat,
                    reflection: reflection
                )
            } label: {
                Label("Submit lab write-up", systemImage: "paperplane.fill")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
            }
            .buttonStyle(.borderedProminent)
            .tint(AppTheme.teal)
            .disabled(
                selectedStudentID == nil
                    || !hasAttachedSample
                    || reflection.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            )
        }

        Button("Reset all dummy data") {
            store.resetAllDemoData()
            selectedStudentID = nil
            hasAttachedSample = false
            receipt = nil
            selectDefaultStudentIfNeeded()
        }
        .font(.footnote)
        .foregroundStyle(.secondary)
    }

    private var studentMenu: some View {
        Menu {
            Section("Demo as student") {
                ForEach(store.submissions) { submission in
                    Button {
                        selectedStudentID = submission.student.id
                    } label: {
                        if submission.student.id == selectedStudentID {
                            Label(submission.student.displayName, systemImage: "checkmark")
                        } else {
                            Text("\(submission.student.displayName) · \(submission.timing.label)")
                        }
                    }
                }
            }
        } label: {
            InitialsAvatar(initials: selectedStudent?.displayName.studentInitials ?? "ST", size: 36)
        }
        .accessibilityLabel("Choose demo student. Current student: \(selectedStudent?.displayName ?? "None")")
    }

    private func selectDefaultStudentIfNeeded() {
        guard selectedStudentID == nil || selectedStudent == nil else { return }

        if let initialStudentID,
           store.submissions.contains(where: { $0.student.id == initialStudentID }) {
            selectedStudentID = initialStudentID
            return
        }

        selectedStudentID = store.submissions.first(where: { $0.timing == .notSubmitted })?.student.id
            ?? store.submissions.first?.student.id
    }
}

private struct JourneyStep: View {
    let number: Int
    let label: String
    let isActive: Bool

    var body: some View {
        VStack(spacing: 5) {
            Text("\(number)")
                .font(.caption.bold())
                .foregroundStyle(isActive ? .white : .secondary)
                .frame(width: 28, height: 28)
                .background(isActive ? AppTheme.teal : Color.secondary.opacity(0.14), in: Circle())
            Text(label)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(isActive ? AppTheme.navy : .secondary)
        }
    }
}

private struct SubmissionStatusPill: View {
    let timing: SubmissionTiming

    var body: some View {
        Label(
            timing == .notSubmitted ? "To do" : "Submitted",
            systemImage: timing == .notSubmitted ? "clock.fill" : "checkmark.circle.fill"
        )
        .font(.caption.weight(.semibold))
        .foregroundStyle(timing == .notSubmitted ? Color.orange : AppTheme.teal)
        .padding(.horizontal, 9)
        .padding(.vertical, 6)
        .background(
            timing == .notSubmitted ? AppTheme.goldSoft : AppTheme.tealSoft,
            in: Capsule()
        )
    }
}

private extension String {
    var studentInitials: String {
        split(separator: " ")
            .prefix(2)
            .compactMap(\.first)
            .map(String.init)
            .joined()
    }
}
