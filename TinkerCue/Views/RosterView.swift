import SwiftUI

struct RosterView: View {
    @Environment(ReviewStore.self) private var store

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 14) {
                        InitialsAvatar(initials: store.selectedInstructor.initials, size: 48)
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Saturday Robotics")
                                .font(.headline)
                            Text("\(store.submissions.count) students · Ages 11–17")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 6)
                }

                Section("Students") {
                    ForEach(store.submissions.sorted {
                        $0.student.displayName < $1.student.displayName
                    }) { submission in
                        NavigationLink {
                            RosterStudentView(submission: submission)
                        } label: {
                            HStack(spacing: 12) {
                                InitialsAvatar(initials: submission.student.displayName.rosterInitials, size: 38)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(submission.student.displayName)
                                    Text("Age \(submission.student.age) · \(submission.timing.label)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .padding(.vertical, 3)
                        }
                    }
                }
            }
            .navigationTitle("Class roster")
        }
    }
}

private struct RosterStudentView: View {
    let submission: LabSubmission

    var body: some View {
        List {
            Section("Student") {
                LabeledContent("Name", value: submission.student.displayName)
                LabeledContent("Age", value: "\(submission.student.age)")
                LabeledContent("Submission", value: submission.timing.label)
            }

            Section {
                if submission.student.supportPreferences.isEmpty {
                    Text("No preferences recorded")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(submission.student.supportPreferences, id: \.self) { preference in
                        Label(preference, systemImage: "checkmark.circle")
                    }
                }
            } header: {
                Text("Student-selected supports")
            } footer: {
                Text("Support preferences help the instructor prepare accessible feedback. They are excluded from automated priority rules.")
            }
        }
        .navigationTitle(submission.student.displayName)
        .navigationBarTitleDisplayMode(.inline)
    }
}

private extension String {
    var rosterInitials: String {
        split(separator: " ")
            .prefix(2)
            .compactMap(\.first)
            .map(String.init)
            .joined()
    }
}
