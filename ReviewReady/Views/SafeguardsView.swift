import SwiftUI

struct SafeguardsView: View {
    let onClose: (() -> Void)?

    init(onClose: (() -> Void)? = nil) {
        self.onClose = onClose
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    prototypeBanner
                    authorityCard
                    inputsCard
                    accessibilityCard
                    reliabilityCard
                    privacyCard
                }
                .padding(16)
                .padding(.bottom, 110)
            }
            .scrollIndicators(.visible)
            .scrollBounceBehavior(.always, axes: .vertical)
            .background(AppTheme.canvas)
            .navigationTitle("How it works")
            .toolbar {
                if let onClose {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Done", action: onClose)
                    }
                }
            }
        }
    }

    private var prototypeBanner: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "hammer.fill")
                .foregroundStyle(AppTheme.navy)
            VStack(alignment: .leading, spacing: 4) {
                Text("Prototype mode")
                    .font(.headline)
                Text("This build uses fictional sample submissions. It is not connected to a school platform and must not be used for educational decisions yet.")
                    .font(.subheadline)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(AppTheme.goldSoft, in: RoundedRectangle(cornerRadius: 20))
    }

    private var authorityCard: some View {
        SafeguardCard(
            icon: "person.badge.key.fill",
            title: "Instructors keep authority",
            summary: "The assistant sorts and points to evidence. It never grades, sends feedback, or changes a student’s status.",
            points: [
                "Every suggestion requires an instructor decision",
                "Instructors can override every flag",
                "Student responses stay attached for reconsideration"
            ]
        )
    }

    private var inputsCard: some View {
        SafeguardCard(
            icon: "list.bullet.clipboard.fill",
            title: "What can affect the queue",
            summary: "Only workflow evidence is used in this prototype.",
            points: [
                "Roster match confidence",
                "Submission timestamp or no visible file",
                "Whether required sections were detected",
                "Passages selected for instructor conversation"
            ],
            footer: "Every flag names its source, explanation, and evidence."
        )
    }

    private var accessibilityCard: some View {
        SafeguardCard(
            icon: "accessibility.fill",
            title: "Differences are not deficiencies",
            summary: "The following information is excluded from priority rules:",
            points: [
                "Language and multilingual writing",
                "Age, disability, or learning plan",
                "Student-selected support preferences",
                "Access to devices or internet at home"
            ],
            footer: "Audio, video, images, and handwritten work are routed for a format check—not marked missing."
        )
    }

    private var reliabilityCard: some View {
        SafeguardCard(
            icon: "checkmark.seal.fill",
            title: "Required before a real pilot",
            summary: "The sample data proves the interface, not the accuracy of the workflow.",
            points: [
                "Test with consented, de-identified submissions",
                "Compare every flag with two instructor reviews",
                "Measure false flags across language and format groups",
                "Pause deployment when performance gaps appear"
            ]
        )
    }

    private var privacyCard: some View {
        SafeguardCard(
            icon: "lock.shield.fill",
            title: "Privacy boundary",
            summary: "This prototype keeps its fictional data in memory and sends nothing to an AI service.",
            points: [
                "Use minimum necessary student information",
                "Encrypt stored and transmitted records",
                "Set short retention periods for submissions",
                "Keep an audit history of human decisions and overrides"
            ],
            footer: "A school privacy and security review is required before connecting real accounts."
        )
    }
}

private struct SafeguardCard: View {
    let icon: String
    let title: String
    let summary: String
    let points: [String]
    var footer: String? = nil

    var body: some View {
        SectionCard {
            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundStyle(AppTheme.navy)

            Text(summary)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.top, 6)

            VStack(alignment: .leading, spacing: 9) {
                ForEach(points, id: \.self) { point in
                    HStack(alignment: .top, spacing: 9) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(AppTheme.teal)
                        Text(point)
                            .font(.subheadline)
                    }
                }
            }
            .padding(.top, 12)

            if let footer {
                Text(footer)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.top, 12)
            }
        }
    }
}
