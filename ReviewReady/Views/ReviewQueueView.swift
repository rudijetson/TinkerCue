import SwiftUI

struct ReviewQueueView: View {
    @Environment(ReviewStore.self) private var store
    let onOpenStudentExperience: (UUID) -> Void

    var body: some View {
        @Bindable var store = store

        NavigationStack {
            ZStack {
                AppTheme.canvas.ignoresSafeArea()

                ScrollView {
                    LazyVStack(spacing: 16) {
                        ReviewHeader()
                        if let receipt = store.lastUploadReceipt,
                           let uploaded = store.triagedSubmissions.first(where: { $0.id == receipt.submissionID }) {
                            NavigationLink(value: uploaded) {
                                LatestUploadBanner(receipt: receipt)
                            }
                            .buttonStyle(.plain)
                        }
                        ProgressSummary()
                        FilterStrip(selection: $store.selectedFilter)

                        if store.filteredSubmissions.isEmpty {
                            ContentUnavailableView(
                                "No submissions found",
                                systemImage: "magnifyingglass",
                                description: Text("Try another filter or search term.")
                            )
                            .padding(.top, 28)
                        } else {
                            ForEach(store.filteredSubmissions) { item in
                                NavigationLink(value: item) {
                                    SubmissionCard(item: item)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 110)
                }
                .scrollIndicators(.visible)
                .scrollBounceBehavior(.always, axes: .vertical)
            }
            .navigationDestination(for: TriagedSubmission.self) { item in
                SubmissionDetailView(
                    item: item,
                    onOpenStudentExperience: onOpenStudentExperience
                )
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        ForEach(store.instructors) { instructor in
                            Button {
                                store.selectedInstructor = instructor
                            } label: {
                                if instructor == store.selectedInstructor {
                                    Label(instructor.name, systemImage: "checkmark")
                                } else {
                                    Text(instructor.name)
                                }
                            }
                        }
                    } label: {
                        InitialsAvatar(initials: store.selectedInstructor.initials, size: 36)
                    }
                    .accessibilityLabel("Choose instructor. Current instructor: \(store.selectedInstructor.name)")
                }
            }
            .searchable(text: $store.searchText, prompt: "Search students")
        }
    }
}

private struct LatestUploadBanner: View {
    let receipt: DemoUploadReceipt

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "arrow.down.doc.fill")
                .font(.title3)
                .foregroundStyle(AppTheme.teal)
            VStack(alignment: .leading, spacing: 3) {
                Text("NEW STUDENT UPLOAD")
                    .font(.caption2.weight(.bold))
                    .tracking(1)
                    .foregroundStyle(AppTheme.teal)
                Text("\(receipt.studentName) · \(receipt.filename)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.navy)
                Text("Open the evidence and continue the instructor review.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption.bold())
                .foregroundStyle(.tertiary)
        }
        .padding(15)
        .background(AppTheme.tealSoft, in: RoundedRectangle(cornerRadius: 18))
        .overlay {
            RoundedRectangle(cornerRadius: 18)
                .stroke(AppTheme.teal.opacity(0.25))
        }
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens the new submission")
    }
}

private struct ReviewHeader: View {
    @Environment(ReviewStore.self) private var store

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text("SATURDAY REVIEW")
                .font(.caption.weight(.bold))
                .tracking(1.4)
                .foregroundStyle(AppTheme.teal)

            Text("Good morning, \(store.selectedInstructor.name.components(separatedBy: " ").first ?? "Instructor")")
                .font(.largeTitle.bold())
                .foregroundStyle(AppTheme.navy)

            Text("Obstacle-Avoidance Lab · 24 students")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 4)
    }
}

private struct ProgressSummary: View {
    @Environment(ReviewStore.self) private var store

    private var progress: Double {
        Double(store.reviewedCount) / Double(max(store.submissions.count, 1))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Your review progress")
                        .font(.headline)
                    Text("\(store.reviewedCount) of \(store.submissions.count) decisions saved")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.78))
                }

                Spacer()

                Text(progress, format: .percent.precision(.fractionLength(0)))
                    .font(.title2.bold())
            }

            ProgressView(value: progress)
                .tint(AppTheme.gold)
                .background(.white.opacity(0.18), in: Capsule())

            HStack(spacing: 10) {
                SummaryMetric(value: store.reviewFirstCount, label: "Review first", icon: "exclamationmark.circle.fill")
                SummaryMetric(value: store.missingCount, label: "Not submitted", icon: "clock.badge.exclamationmark.fill")
                SummaryMetric(value: store.submissions.count - store.missingCount, label: "Received", icon: "doc.text.fill")
            }
        }
        .foregroundStyle(.white)
        .padding(20)
        .background(
            LinearGradient(
                colors: [AppTheme.navy, Color(red: 0.08, green: 0.29, blue: 0.37)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 24)
        )
        .accessibilityElement(children: .contain)
    }
}

private struct SummaryMetric: View {
    let value: Int
    let label: String
    let icon: String

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Label("\(value)", systemImage: icon)
                .font(.headline)
            Text(label)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.78))
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
    }
}

private struct FilterStrip: View {
    @Binding var selection: QueueFilter

    var body: some View {
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: 104), spacing: 8)],
            alignment: .leading,
            spacing: 8
        ) {
            ForEach(QueueFilter.allCases) { filter in
                Button {
                    selection = filter
                } label: {
                    Text(filter.rawValue)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                        .frame(maxWidth: .infinity)
                        .foregroundStyle(selection == filter ? Color.white : AppTheme.navy)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 9)
                        .background(selection == filter ? AppTheme.teal : Color(.secondarySystemBackground), in: Capsule())
                }
                .accessibilityAddTraits(selection == filter ? .isSelected : [])
            }
        }
    }
}

private struct SubmissionCard: View {
    let item: TriagedSubmission

    var body: some View {
        HStack(spacing: 14) {
            InitialsAvatar(initials: item.submission.student.displayName.initials, size: 48)

            VStack(alignment: .leading, spacing: 7) {
                Text(item.submission.student.displayName)
                    .font(.headline)
                    .foregroundStyle(AppTheme.navy)

                HStack(spacing: 6) {
                    Text(item.submission.timing.label)
                    if let submittedAt = item.submission.submittedAt {
                        Text("·")
                        Text(submittedAt, format: .dateTime.hour().minute())
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)

                PriorityBadge(priority: item.priority)
            }

            Spacer(minLength: 8)

            Image(systemName: "chevron.right")
                .font(.caption.bold())
                .foregroundStyle(.tertiary)
        }
        .padding(16)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 20))
        .overlay(alignment: .leading) {
            RoundedRectangle(cornerRadius: 4)
                .fill(item.priority.color)
                .frame(width: 4)
                .padding(.vertical, 14)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(item.submission.student.displayName), \(item.submission.timing.label), \(item.priority.label)")
        .accessibilityHint("Opens the submission review")
    }
}

private extension String {
    var initials: String {
        split(separator: " ")
            .prefix(2)
            .compactMap(\.first)
            .map(String.init)
            .joined()
    }
}
