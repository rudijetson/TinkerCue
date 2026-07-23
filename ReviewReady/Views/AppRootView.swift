import SwiftUI

struct AppRootView: View {
    @State private var experience: DemoExperience?
    @State private var instructorTab: InstructorTab = .queue
    @State private var preferredStudentID: UUID?

    var body: some View {
        Group {
            switch experience {
            case .student:
                StudentPortalView(
                    initialStudentID: preferredStudentID,
                    onOpenTeacherQueue: {
                        instructorTab = .queue
                        experience = .instructor
                    },
                    onExitExperience: {
                        experience = nil
                    }
                )
            case .instructor:
                InstructorWorkspaceView(
                    selectedTab: $instructorTab,
                    onOpenStudentExperience: { studentID in
                        preferredStudentID = studentID
                        experience = .student
                    },
                    onChooseExperience: {
                        experience = nil
                    }
                )
            case nil:
                ExperiencePickerView { selection in
                    if selection == .instructor {
                        instructorTab = .queue
                    }
                    experience = selection
                }
            }
        }
        .tint(AppTheme.teal)
    }
}

private enum DemoExperience: Hashable {
    case student
    case instructor
}

private struct ExperiencePickerView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    let onSelect: (DemoExperience) -> Void

    var body: some View {
        NavigationStack {
            GeometryReader { proxy in
                ScrollView {
                    VStack(spacing: 18) {
                        welcomeCard

                        Text("Choose where to begin")
                            .font(.title3.bold())
                            .foregroundStyle(AppTheme.navy)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.top, 6)

                        if horizontalSizeClass == .regular {
                            HStack(alignment: .top, spacing: 16) {
                                studentChoice
                                instructorChoice
                            }

                            regularWorkflowSummary
                        } else {
                            studentChoice
                            instructorChoice
                        }

                        Label(
                            "For a complete showcase, start as a student and continue directly into the teacher queue.",
                            systemImage: "play.circle.fill"
                        )
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(4)
                    }
                    .frame(maxWidth: horizontalSizeClass == .regular ? 980 : .infinity)
                    .frame(
                        minHeight: max(proxy.size.height - 32, 0),
                        alignment: .top
                    )
                    .padding(16)
                    .frame(maxWidth: .infinity)
                }
                .scrollIndicators(.visible)
                .scrollBounceBehavior(.always, axes: .vertical)
            }
            .background(AppTheme.canvas)
            .navigationTitle("TinkerCue")
            .navigationBarTitleDisplayMode(horizontalSizeClass == .regular ? .inline : .large)
        }
    }

    private var studentChoice: some View {
        ExperienceChoiceCard(
            eyebrow: "STUDENT EXPERIENCE",
            title: "Submit lab work",
            description: "Choose a format, attach fictional work, and send it to the instructor queue.",
            icon: "square.and.arrow.up.fill",
            buttonTitle: "Start student experience"
        ) {
            onSelect(.student)
        }
    }

    private var instructorChoice: some View {
        ExperienceChoiceCard(
            eyebrow: "INSTRUCTOR WORKSPACE",
            title: "Review submissions",
            description: "Read each answer beside its rubric, score the work, and publish feedback.",
            icon: "tray.full.fill",
            buttonTitle: "Open instructor workspace"
        ) {
            onSelect(.instructor)
        }
    }

    private var welcomeCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("FICTIONAL PROTOTYPE")
                .font(.caption.weight(.bold))
                .tracking(1.2)
                .foregroundStyle(AppTheme.gold)
            Text("One workflow, two clear experiences")
                .font(.title2.bold())
            Text("Students share their work. Instructors organize the queue, review the original evidence, and make every final decision.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.82))
            Label("No real accounts or AI services are connected", systemImage: "lock.shield.fill")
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

    private var regularWorkflowSummary: some View {
        SectionCard {
            Text("WHAT HAPPENS NEXT")
                .font(.caption2.weight(.bold))
                .tracking(1)
                .foregroundStyle(AppTheme.teal)

            HStack(alignment: .top, spacing: 18) {
                LandingFlowStep(
                    number: "1",
                    title: "Organize the queue",
                    detail: "Match submissions, surface missing work, and keep accessibility needs out of priority rules.",
                    icon: "tray.full.fill"
                )

                Divider()

                LandingFlowStep(
                    number: "2",
                    title: "Review answer + rubric",
                    detail: "Read each student answer beside the matching expectation, then choose the score yourself.",
                    icon: "rectangle.split.2x1.fill"
                )

                Divider()

                LandingFlowStep(
                    number: "3",
                    title: "Publish and respond",
                    detail: "Preview the exact feedback, publish it deliberately, and preserve the student’s right to respond.",
                    icon: "paperplane.fill"
                )
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 12)
        }
    }
}

private struct LandingFlowStep: View {
    let number: String
    let title: String
    let detail: String
    let icon: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle()
                    .fill(AppTheme.tealSoft)
                Text(number)
                    .font(.headline.bold())
                    .foregroundStyle(AppTheme.teal)
            }
            .frame(width: 38, height: 38)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 5) {
                Label(title, systemImage: icon)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.navy)
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .accessibilityElement(children: .combine)
    }
}

private struct ExperienceChoiceCard: View {
    let eyebrow: String
    let title: String
    let description: String
    let icon: String
    let buttonTitle: String
    let action: () -> Void

    var body: some View {
        SectionCard {
            HStack(alignment: .top, spacing: 14) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(AppTheme.teal)
                    .frame(width: 48, height: 48)
                    .background(AppTheme.tealSoft, in: RoundedRectangle(cornerRadius: 14))

                VStack(alignment: .leading, spacing: 5) {
                    Text(eyebrow)
                        .font(.caption2.weight(.bold))
                        .tracking(0.8)
                        .foregroundStyle(AppTheme.teal)
                    Text(title)
                        .font(.title3.bold())
                        .foregroundStyle(AppTheme.navy)
                    Text(description)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            Button(action: action) {
                Label(buttonTitle, systemImage: "arrow.right.circle.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(AppTheme.teal)
            .padding(.top, 16)
        }
    }
}
