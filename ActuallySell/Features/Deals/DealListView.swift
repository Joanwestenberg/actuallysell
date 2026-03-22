import SwiftUI
import SwiftData
import ActuallySellData

struct DealListView: View {
    let pipeline: Pipeline
    @Bindable var router: NavigationRouter
    let viewModel: DealsViewModel
    @Environment(\.modelContext) private var context

    var body: some View {
        List(selection: $router.selectedDealID) {
            ForEach(pipeline.sortedStages) { stage in
                Section {
                    ForEach(stage.deals.sorted(by: { $0.sortOrder < $1.sortOrder })) { deal in
                        DealListRow(deal: deal)
                            .tag(deal.id)
                    }
                } header: {
                    HStack {
                        Circle()
                            .fill(Color(hex: stage.color))
                            .frame(width: 8, height: 8)
                        Text(stage.name)
                        Spacer()
                        Text("\(stage.dealCount) deals")
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }
}

struct DealListRow: View {
    let deal: Deal

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(deal.title)
                    .font(.headline)
                if let company = deal.company {
                    Text(company.name)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Text(deal.formattedValue)
                .font(.body.monospacedDigit())
                .foregroundStyle(.secondary)

            if let probability = deal.probability {
                Text("\(probability)%")
                    .font(.caption.monospacedDigit())
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(.quaternary, in: Capsule())
            }

            if let closeDate = deal.expectedCloseDate {
                Text(closeDate, style: .date)
                    .font(.caption)
                    .foregroundStyle(closeDate < .now ? .red : .tertiary)
            }
        }
        .padding(.vertical, 2)
    }
}
