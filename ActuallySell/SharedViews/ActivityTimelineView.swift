import SwiftUI
import ActuallySellData

struct ActivityTimelineView: View {
    let activities: [Activity]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(activities.prefix(20).enumerated()), id: \.element.id) { index, activity in
                HStack(alignment: .top, spacing: 12) {
                    // Timeline dot + line
                    VStack(spacing: 0) {
                        Circle()
                            .fill(colorForType(activity.type))
                            .frame(width: 8, height: 8)
                            .padding(.top, 6)

                        if index < activities.prefix(20).count - 1 {
                            Rectangle()
                                .fill(.quaternary)
                                .frame(width: 1)
                                .frame(maxHeight: .infinity)
                        }
                    }
                    .frame(width: 8)

                    // Content
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Image(systemName: activity.type.icon)
                                .font(.caption)
                                .foregroundStyle(colorForType(activity.type))

                            Text(activity.summary)
                                .font(.body)

                            Spacer()

                            Text(activity.occurredAt, style: .relative)
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                        }

                        if let details = activity.details {
                            Text(details)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.bottom, 16)
                }
            }
        }
        .padding(.vertical, 4)
    }

    private func colorForType(_ type: ActivityType) -> Color {
        switch type {
        case .call: return .blue
        case .email: return .orange
        case .meeting: return .purple
        case .note: return .gray
        case .stageChange: return .cyan
        case .created: return .green
        case .completed: return .green
        }
    }
}
