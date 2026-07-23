import SwiftUI

enum AppTheme {
    static let navy = Color(red: 0.08, green: 0.17, blue: 0.28)
    static let teal = Color(red: 0.09, green: 0.48, blue: 0.45)
    static let tealSoft = Color(red: 0.87, green: 0.95, blue: 0.93)
    static let gold = Color(red: 0.91, green: 0.64, blue: 0.23)
    static let goldSoft = Color(red: 1.00, green: 0.95, blue: 0.84)
    static let coral = Color(red: 0.82, green: 0.28, blue: 0.25)
    static let coralSoft = Color(red: 0.99, green: 0.91, blue: 0.90)
    static let canvas = Color(red: 0.96, green: 0.96, blue: 0.94)
}

extension ReviewPriority {
    var color: Color {
        switch self {
        case .first: AppTheme.coral
        case .check: Color(red: 0.68, green: 0.42, blue: 0.05)
        case .ready: AppTheme.teal
        }
    }

    var backgroundColor: Color {
        switch self {
        case .first: AppTheme.coralSoft
        case .check: AppTheme.goldSoft
        case .ready: AppTheme.tealSoft
        }
    }

    var icon: String {
        switch self {
        case .first: "exclamationmark.circle.fill"
        case .check: "eye.circle.fill"
        case .ready: "checkmark.circle.fill"
        }
    }
}

struct PriorityBadge: View {
    let priority: ReviewPriority

    var body: some View {
        Label(priority.label, systemImage: priority.icon)
            .font(.caption.weight(.semibold))
            .foregroundStyle(priority.color)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(priority.backgroundColor, in: Capsule())
    }
}

struct SectionCard<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            content
        }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(18)
            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 20))
            .overlay {
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.primary.opacity(0.06), lineWidth: 1)
            }
    }
}

struct InitialsAvatar: View {
    let initials: String
    var size: CGFloat = 40

    var body: some View {
        Text(initials)
            .font(.system(size: size * 0.34, weight: .bold, design: .rounded))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(AppTheme.teal, in: Circle())
            .accessibilityHidden(true)
    }
}
