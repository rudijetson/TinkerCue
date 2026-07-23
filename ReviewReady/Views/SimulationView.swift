import SwiftUI

struct SimulationView: View {
    @Environment(ReviewStore.self) private var store

    let onClose: (() -> Void)?

    init(onClose: (() -> Void)? = nil) {
        self.onClose = onClose
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    simulationHeader
                    stageTimeline
                    stageDetail
                    controls
                }
                .padding(16)
                .padding(.bottom, 110)
            }
            .scrollIndicators(.visible)
            .scrollBounceBehavior(.always, axes: .vertical)
            .background(AppTheme.canvas)
            .navigationTitle("Workflow demo")
            .toolbar {
                if let onClose {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Done", action: onClose)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Reset", systemImage: "arrow.counterclockwise") {
                        store.resetSimulation()
                    }
                }
            }
        }
    }

    private var simulationHeader: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("FULL PROCESS · DUMMY DATA")
                        .font(.caption.weight(.bold))
                        .tracking(1.2)
                        .foregroundStyle(AppTheme.gold)
                    Text(store.isSimulationComplete ? "Simulation complete" : "From upload to follow-up")
                        .font(.title2.bold())
                }
                Spacer()
                Image(systemName: store.isSimulationComplete ? "checkmark.seal.fill" : "gearshape.2.fill")
                    .font(.title2)
                    .foregroundStyle(store.isSimulationComplete ? AppTheme.gold : .white.opacity(0.8))
            }

            Text("Follow 24 fictional students through the same workflow instructors use every Saturday. No real accounts or AI services are connected.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.8))

            ProgressView(
                value: Double(store.simulationStage.rawValue + (store.isSimulationComplete ? 1 : 0)),
                total: Double(SimulationStage.allCases.count)
            )
            .tint(AppTheme.gold)

            Text("Step \(min(store.simulationStage.rawValue + 1, SimulationStage.allCases.count)) of \(SimulationStage.allCases.count)")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white.opacity(0.75))
        }
        .foregroundStyle(.white)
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

    private var stageTimeline: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4),
            spacing: 10
        ) {
            ForEach(SimulationStage.allCases) { stage in
                VStack(spacing: 6) {
                    Image(systemName: timelineIcon(for: stage))
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(timelineColor(for: stage))
                        .frame(width: 34, height: 34)
                        .background(timelineBackground(for: stage), in: Circle())
                    Text(stage.shortTitle)
                        .font(.caption2.weight(stage == store.simulationStage ? .bold : .regular))
                        .foregroundStyle(stage == store.simulationStage ? AppTheme.navy : .secondary)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .accessibilityElement(children: .contain)
    }

    @ViewBuilder
    private var stageDetail: some View {
        SectionCard {
            Label(store.simulationStage.title, systemImage: store.simulationStage.icon)
                .font(.title3.bold())
                .foregroundStyle(AppTheme.navy)

            Text(stageDescription)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.top, 5)

            Divider().padding(.vertical, 12)

            VStack(spacing: 12) {
                ForEach(stageResults) { result in
                    SimulationResultRow(result: result)
                }
            }

            if store.simulationStage == .instructorReview {
                instructorDecisionPreview
            }

            if store.simulationStage == .studentVoice {
                studentResponsePreview
            }
        }
    }

    private var controls: some View {
        VStack(spacing: 10) {
            Button {
                if store.isSimulationComplete {
                    store.resetSimulation()
                } else {
                    store.advanceSimulation()
                }
            } label: {
                Label(
                    store.isSimulationComplete ? "Replay simulation" : store.simulationStage.actionLabel,
                    systemImage: store.isSimulationComplete ? "arrow.counterclockwise" : "arrow.right.circle.fill"
                )
                .frame(maxWidth: .infinity)
                .padding(.vertical, 5)
            }
            .buttonStyle(.borderedProminent)
            .tint(AppTheme.teal)

            if store.simulationStage != .intake && !store.isSimulationComplete {
                Button("Back") {
                    store.goBackInSimulation()
                }
                .buttonStyle(.bordered)
                .tint(AppTheme.navy)
            }
        }
    }

    private var instructorDecisionPreview: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("HUMAN DECISION EXAMPLE")
                .font(.caption2.weight(.bold))
                .tracking(1)
                .foregroundStyle(AppTheme.teal)
            Text("Maria reviews Amina’s actual passage and plans a short conversation about variable sensor readings. The app does not assign a grade.")
                .font(.subheadline)
            Label("Instructor can accept, revise, or dismiss every suggestion", systemImage: "person.fill.checkmark")
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppTheme.teal)
        }
        .padding(14)
        .background(AppTheme.tealSoft, in: RoundedRectangle(cornerRadius: 14))
        .padding(.top, 14)
    }

    private var studentResponsePreview: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(store.isSimulationComplete ? "RESPONSE ATTACHED" : "STUDENT CHALLENGE EXAMPLE")
                .font(.caption2.weight(.bold))
                .tracking(1)
                .foregroundStyle(AppTheme.teal)
            Text("“I wrote 0 and 100 as examples. My table has the readings from each test.”")
                .font(.subheadline)
            Text("Maria can now reconsider the note with Amina’s context visible.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(14)
        .background(AppTheme.goldSoft, in: RoundedRectangle(cornerRadius: 14))
        .padding(.top, 14)
    }

    private var stageDescription: String {
        switch store.simulationStage {
        case .intake:
            "The demo reads fictional records that represent a cloud classroom export. Import status is separate from academic review."
        case .roster:
            "Each received file is linked to the class roster. Ambiguous names remain visible for human confirmation."
        case .completeness:
            "The app looks for five required components. Alternate formats are routed for confirmation rather than treated as absent."
        case .triage:
            "Rules order the workload using visible evidence. They do not score students or infer ability."
        case .instructorReview:
            "The instructor opens the source evidence, considers student supports, and records the only consequential decision."
        case .supportPlan:
            "Saved instructor notes become a practical plan for feedback, check-ins, and next-session instruction."
        case .studentVoice:
            "A student can add context or challenge a decision. The response is preserved for instructor reconsideration."
        }
    }

    private var stageResults: [SimulationResult] {
        switch store.simulationStage {
        case .intake:
            [
                SimulationResult(icon: "person.3.fill", label: "Expected roster", value: "24 students", tone: .neutral),
                SimulationResult(icon: "doc.text.fill", label: "Files available", value: "21 submissions", tone: .positive),
                SimulationResult(icon: "clock.badge.exclamationmark.fill", label: "No visible file", value: "3 follow-ups", tone: .attention)
            ]
        case .roster:
            [
                SimulationResult(icon: "checkmark.circle.fill", label: "Exact roster match", value: "20", tone: .positive),
                SimulationResult(icon: "person.fill.questionmark", label: "Needs confirmation", value: "1", tone: .attention),
                SimulationResult(icon: "person.crop.circle.badge.exclamationmark", label: "No submission", value: "3", tone: .neutral)
            ]
        case .completeness:
            [
                SimulationResult(icon: "checkmark.circle.fill", label: "All sections found", value: "17", tone: .positive),
                SimulationResult(icon: "eye.circle.fill", label: "Alternate format", value: "2 checks", tone: .attention),
                SimulationResult(icon: "questionmark.circle.fill", label: "Section not detected", value: "2 checks", tone: .attention)
            ]
        case .triage:
            [
                SimulationResult(icon: "exclamationmark.circle.fill", label: "Review first", value: "\(store.reviewFirstCount)", tone: .critical),
                SimulationResult(icon: "eye.circle.fill", label: "Instructor check", value: "4", tone: .attention),
                SimulationResult(icon: "checkmark.circle.fill", label: "Ready for feedback", value: "11", tone: .positive)
            ]
        case .instructorReview:
            [
                SimulationResult(icon: "text.quote", label: "Evidence opened", value: "Amina’s reflection", tone: .neutral),
                SimulationResult(icon: "sparkles", label: "Assistant role", value: "Point to passage", tone: .attention),
                SimulationResult(icon: "person.badge.key.fill", label: "Decision owner", value: "Maria", tone: .positive)
            ]
        case .supportPlan:
            [
                SimulationResult(icon: "bubble.left.fill", label: "Opening check-in", value: "Sensor thresholds", tone: .positive),
                SimulationResult(icon: "rectangle.and.pencil.and.ellipsis", label: "Feedback format", value: "Plain language + example", tone: .neutral),
                SimulationResult(icon: "calendar", label: "When", value: "Before extension lab", tone: .attention)
            ]
        case .studentVoice:
            [
                SimulationResult(icon: "bubble.left.and.text.bubble.right.fill", label: "Response channel", value: "Attached to review", tone: .positive),
                SimulationResult(icon: "arrow.triangle.2.circlepath", label: "Next action", value: "Instructor reconsiders", tone: .attention),
                SimulationResult(icon: "lock.fill", label: "Audit history", value: "Original kept", tone: .neutral)
            ]
        }
    }

    private func timelineIcon(for stage: SimulationStage) -> String {
        if store.isSimulationComplete || stage.rawValue < store.simulationStage.rawValue {
            return "checkmark"
        }
        return stage.icon
    }

    private func timelineColor(for stage: SimulationStage) -> Color {
        if stage == store.simulationStage && !store.isSimulationComplete { return .white }
        if store.isSimulationComplete || stage.rawValue < store.simulationStage.rawValue { return .white }
        return .secondary
    }

    private func timelineBackground(for stage: SimulationStage) -> Color {
        if stage == store.simulationStage && !store.isSimulationComplete { return AppTheme.navy }
        if store.isSimulationComplete || stage.rawValue < store.simulationStage.rawValue { return AppTheme.teal }
        return Color.secondary.opacity(0.12)
    }
}

private struct SimulationResult: Identifiable {
    enum Tone {
        case positive
        case attention
        case critical
        case neutral
    }

    let id = UUID()
    let icon: String
    let label: String
    let value: String
    let tone: Tone

    var color: Color {
        switch tone {
        case .positive: AppTheme.teal
        case .attention: Color(red: 0.68, green: 0.42, blue: 0.05)
        case .critical: AppTheme.coral
        case .neutral: AppTheme.navy
        }
    }
}

private struct SimulationResultRow: View {
    let result: SimulationResult

    var body: some View {
        HStack(spacing: 11) {
            Image(systemName: result.icon)
                .foregroundStyle(result.color)
                .frame(width: 22)
            Text(result.label)
                .font(.subheadline)
            Spacer()
            Text(result.value)
                .font(.subheadline.weight(.semibold))
                .multilineTextAlignment(.trailing)
        }
        .accessibilityElement(children: .combine)
    }
}
