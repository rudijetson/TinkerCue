import SwiftUI

enum InstructorTab: String, CaseIterable, Identifiable, Hashable {
    case queue
    case roster
    case more

    var id: Self { self }

    var title: String {
        switch self {
        case .queue: "Queue"
        case .roster: "Roster"
        case .more: "More"
        }
    }

    var icon: String {
        switch self {
        case .queue: "tray.full.fill"
        case .roster: "person.3.fill"
        case .more: "ellipsis.circle.fill"
        }
    }
}

struct InstructorWorkspaceView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    @Binding var selectedTab: InstructorTab
    let onOpenStudentExperience: (UUID?) -> Void
    let onChooseExperience: () -> Void

    var body: some View {
        Group {
            if horizontalSizeClass == .regular {
                RegularInstructorWorkspace(
                    selectedTab: $selectedTab,
                    onOpenStudentExperience: onOpenStudentExperience,
                    onChooseExperience: onChooseExperience
                )
            } else {
                CompactInstructorWorkspace(
                    selectedTab: $selectedTab,
                    onOpenStudentExperience: onOpenStudentExperience,
                    onChooseExperience: onChooseExperience
                )
            }
        }
    }
}

private struct CompactInstructorWorkspace: View {
    @Binding var selectedTab: InstructorTab
    let onOpenStudentExperience: (UUID?) -> Void
    let onChooseExperience: () -> Void

    var body: some View {
        TabView(selection: $selectedTab) {
            ReviewQueueView { studentID in
                onOpenStudentExperience(studentID)
            }
                .tag(InstructorTab.queue)
                .tabItem {
                    Label(InstructorTab.queue.title, systemImage: InstructorTab.queue.icon)
                }

            RosterView()
                .tag(InstructorTab.roster)
                .tabItem {
                    Label(InstructorTab.roster.title, systemImage: InstructorTab.roster.icon)
                }

            InstructorMoreView(
                onOpenStudentExperience: onOpenStudentExperience,
                onChooseExperience: onChooseExperience
            )
            .tag(InstructorTab.more)
            .tabItem {
                Label(InstructorTab.more.title, systemImage: InstructorTab.more.icon)
            }
        }
        .accessibilityIdentifier("compact-instructor-workspace")
    }
}

private struct RegularInstructorWorkspace: View {
    @Environment(ReviewStore.self) private var store

    @Binding var selectedTab: InstructorTab
    let onOpenStudentExperience: (UUID?) -> Void
    let onChooseExperience: () -> Void

    @State private var selectedSubmissionID: UUID?
    @State private var columnVisibility: NavigationSplitViewVisibility = .all

    private var selectedSubmission: TriagedSubmission? {
        guard let selectedSubmissionID else { return nil }
        return store.triagedSubmissions.first(where: { $0.id == selectedSubmissionID })
    }

    var body: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
            InstructorSidebar(
                selectedTab: $selectedTab,
                selectedSubmissionID: $selectedSubmissionID,
                onOpenStudentExperience: onOpenStudentExperience,
                onChooseExperience: onChooseExperience
            )
            .navigationSplitViewColumnWidth(min: 300, ideal: 350, max: 430)
        } detail: {
            detail
        }
        .navigationSplitViewStyle(.balanced)
        .accessibilityIdentifier("regular-instructor-workspace")
        .onAppear(perform: ensureQueueSelection)
        .onChange(of: selectedTab) { _, tab in
            if tab == .queue {
                ensureQueueSelection()
            }
        }
        .onChange(of: store.selectedInstructor) { _, _ in
            selectedSubmissionID = nil
            ensureQueueSelection()
        }
        .onChange(of: store.filteredSubmissions.map(\.id)) { _, _ in
            ensureQueueSelection()
        }
    }

    @ViewBuilder
    private var detail: some View {
        switch selectedTab {
        case .queue:
            if let selectedSubmission {
                SubmissionDetailView(
                    item: selectedSubmission,
                    onOpenStudentExperience: { studentID in
                        onOpenStudentExperience(studentID)
                    }
                )
                    .id(selectedSubmission.id)
            } else {
                ContentUnavailableView(
                    "Select a submission",
                    systemImage: "doc.text.magnifyingglass",
                    description: Text("Choose a student from the review queue to inspect the original work and complete the rubric.")
                )
            }
        case .roster:
            RosterView()
        case .more:
            InstructorMoreView(
                onOpenStudentExperience: onOpenStudentExperience,
                onChooseExperience: onChooseExperience
            )
        }
    }

    private func ensureQueueSelection() {
        guard selectedTab == .queue else { return }
        let availableIDs = Set(store.filteredSubmissions.map(\.id))
        if let selectedSubmissionID, availableIDs.contains(selectedSubmissionID) {
            return
        }
        selectedSubmissionID = store.filteredSubmissions.first?.id
    }
}

private struct InstructorSidebar: View {
    @Environment(ReviewStore.self) private var store

    @Binding var selectedTab: InstructorTab
    @Binding var selectedSubmissionID: UUID?
    let onOpenStudentExperience: (UUID?) -> Void
    let onChooseExperience: () -> Void

    var body: some View {
        @Bindable var store = store

        List {
            instructorHeader

            Section("Workspace") {
                ForEach(InstructorTab.allCases) { tab in
                    Button {
                        selectedTab = tab
                    } label: {
                        Label(tab.title, systemImage: tab.icon)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(selectedTab == tab ? AppTheme.teal : .primary)
                    .fontWeight(selectedTab == tab ? .semibold : .regular)
                    .accessibilityAddTraits(selectedTab == tab ? .isSelected : [])
                    .accessibilityIdentifier("regular-workspace-\(tab.rawValue)")
                }
            }

            if selectedTab == .queue {
                queueControls(selection: $store.selectedFilter)

                Section("Students · \(store.filteredSubmissions.count)") {
                    if store.filteredSubmissions.isEmpty {
                        ContentUnavailableView(
                            "No submissions",
                            systemImage: "magnifyingglass",
                            description: Text("Try another filter or search term.")
                        )
                    } else {
                        ForEach(store.filteredSubmissions) { item in
                            Button {
                                selectedSubmissionID = item.id
                            } label: {
                                RegularQueueRow(
                                    item: item,
                                    isSelected: selectedSubmissionID == item.id
                                )
                            }
                            .buttonStyle(.plain)
                            .listRowBackground(
                                selectedSubmissionID == item.id
                                    ? AppTheme.tealSoft
                                    : Color.clear
                            )
                            .accessibilityAddTraits(selectedSubmissionID == item.id ? .isSelected : [])
                            .accessibilityIdentifier("regular-submission-\(item.id.uuidString)")
                        }
                    }
                }
            }
        }
        .listStyle(.sidebar)
        .scrollContentBackground(.hidden)
        .background(AppTheme.canvas)
        .navigationTitle("TinkerCue")
        .searchable(text: $store.searchText, prompt: "Search students")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                instructorMenu
            }
        }
        .accessibilityIdentifier("instructor-split-sidebar")
    }

    private var instructorHeader: some View {
        HStack(spacing: 12) {
            InitialsAvatar(initials: store.selectedInstructor.initials, size: 44)
            VStack(alignment: .leading, spacing: 3) {
                Text(store.selectedInstructor.name)
                    .font(.headline)
                    .foregroundStyle(AppTheme.navy)
                Text("\(store.reviewedCount) of \(store.submissions.count) reviewed")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 6)
        .accessibilityElement(children: .combine)
    }

    private func queueControls(selection: Binding<QueueFilter>) -> some View {
        Section("Review queue") {
            Picker("Priority", selection: selection) {
                ForEach(QueueFilter.allCases) { filter in
                    Text(filter.rawValue).tag(filter)
                }
            }

            HStack {
                Label("\(store.reviewFirstCount) first", systemImage: "exclamationmark.circle.fill")
                    .foregroundStyle(AppTheme.coral)
                Spacer()
                Label("\(store.missingCount) missing", systemImage: "clock.badge.exclamationmark.fill")
                    .foregroundStyle(.secondary)
            }
            .font(.caption.weight(.semibold))
        }
    }

    private var instructorMenu: some View {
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
            Image(systemName: "person.crop.circle.badge.chevron.down")
        }
        .accessibilityLabel("Choose instructor. Current instructor: \(store.selectedInstructor.name)")
    }
}

private struct RegularQueueRow: View {
    let item: TriagedSubmission
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(item.priority.color)
                .frame(width: 8, height: 8)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text(item.submission.student.displayName)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.navy)
                HStack(spacing: 5) {
                    Text(item.priority.label)
                    Text("·")
                    Text(item.submission.timing.label)
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            }

            Spacer(minLength: 4)

            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(AppTheme.teal)
            }
        }
        .padding(.vertical, 5)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(item.submission.student.displayName), \(item.priority.label), \(item.submission.timing.label)")
    }
}

struct InstructorMoreView: View {
    @Environment(ReviewStore.self) private var store

    let onOpenStudentExperience: (UUID?) -> Void
    let onChooseExperience: () -> Void

    @State private var presentedPage: MorePage?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    SectionCard {
                        Label("Instructor workspace", systemImage: "person.badge.key.fill")
                            .font(.title3.bold())
                            .foregroundStyle(AppTheme.navy)
                        Text("The daily workspace stays focused on the queue and roster. Demo and reference material live here.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .padding(.top, 6)
                    }

                    MoreActionCard(
                        title: "Process tour",
                        description: "Walk through the seven fictional processing stages.",
                        icon: "play.square.stack.fill",
                        identifier: "more-process-tour"
                    ) {
                        presentedPage = .process
                    }

                    MoreActionCard(
                        title: "Safeguards",
                        description: "Review authority, accessibility, reliability, and privacy boundaries.",
                        icon: "checkmark.shield.fill",
                        identifier: "more-safeguards"
                    ) {
                        presentedPage = .safeguards
                    }

                    MoreActionCard(
                        title: "Student upload demo",
                        description: "Switch roles and submit fictional work as a student.",
                        icon: "square.and.arrow.up.fill",
                        identifier: "more-student-demo"
                    ) {
                        onOpenStudentExperience(nil)
                    }

                    VStack(spacing: 12) {
                        Button("Choose another experience", systemImage: "arrow.triangle.2.circlepath") {
                            onChooseExperience()
                        }
                        .buttonStyle(.bordered)
                        .tint(AppTheme.navy)

                        Button("Reset all dummy data", systemImage: "arrow.counterclockwise") {
                            store.resetAllDemoData()
                        }
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    }
                    .padding(.top, 4)
                }
                .padding(16)
                .padding(.bottom, 110)
            }
            .scrollIndicators(.visible)
            .scrollBounceBehavior(.always, axes: .vertical)
            .background(AppTheme.canvas)
            .navigationTitle("More")
        }
        .sheet(item: $presentedPage) { page in
            switch page {
            case .process:
                SimulationView {
                    presentedPage = nil
                }
            case .safeguards:
                SafeguardsView {
                    presentedPage = nil
                }
            }
        }
    }
}

private struct MoreActionCard: View {
    let title: String
    let description: String
    let icon: String
    let identifier: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(AppTheme.teal)
                    .frame(width: 44, height: 44)
                    .background(AppTheme.tealSoft, in: RoundedRectangle(cornerRadius: 12))
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(AppTheme.navy)
                    Text(description)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 8)
                Image(systemName: "chevron.right")
                    .font(.caption.bold())
                    .foregroundStyle(.tertiary)
            }
            .padding(16)
            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 20))
            .overlay {
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.primary.opacity(0.06), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(identifier)
    }
}

private enum MorePage: String, Identifiable {
    case process
    case safeguards

    var id: String { rawValue }
}
