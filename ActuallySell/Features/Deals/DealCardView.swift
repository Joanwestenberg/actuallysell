import SwiftUI
import ActuallySellData

struct DealCardView: View {
    let deal: Deal

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(deal.title)
                .font(.headline)
                .lineLimit(2)

            if let company = deal.company {
                HStack(spacing: 4) {
                    Image(systemName: "building.2")
                        .font(.caption)
                    Text(company.name)
                        .font(.subheadline)
                }
                .foregroundStyle(.secondary)
            }

            HStack {
                Text(deal.formattedValue)
                    .font(.body.monospacedDigit().bold())
                    .foregroundStyle(.primary)

                Spacer()

                if let probability = deal.probability {
                    HStack(spacing: 3) {
                        Image(systemName: "percent")
                            .font(.caption2)
                        Text("\(probability)")
                            .font(.caption.monospacedDigit())
                    }
                    .foregroundStyle(.secondary)
                }
            }

            if let closeDate = deal.expectedCloseDate {
                HStack(spacing: 4) {
                    Image(systemName: "calendar")
                        .font(.caption)
                    Text(closeDate, style: .date)
                        .font(.caption)
                }
                .foregroundStyle(closeDate < .now ? .red : .tertiary)
            }

            if !deal.contacts.isEmpty {
                HStack(spacing: -6) {
                    ForEach(deal.contacts.prefix(3)) { contact in
                        InitialsAvatar(initials: contact.initials, size: 22)
                            .overlay(Circle().stroke(.background, lineWidth: 2))
                    }
                    if deal.contacts.count > 3 {
                        Text("+\(deal.contacts.count - 3)")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .padding(.leading, 8)
                    }
                }
            }
        }
        .padding(12)
        .background(.background, in: RoundedRectangle(cornerRadius: 8))
        .shadow(color: .black.opacity(0.06), radius: 2, y: 1)
    }
}
