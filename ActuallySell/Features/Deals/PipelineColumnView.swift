import SwiftUI
import SwiftData
import ActuallySellData

struct PipelineColumnView: View {
    let stage: DealStage
    @Bindable var router: NavigationRouter
    let viewModel: DealsViewModel
    @Environment(\.modelContext) private var context
    @State private var isTargeted = false

    private var deals: [Deal] {
        stage.deals.sorted { $0.sortOrder < $1.sortOrder }
    }

    private var totalValue: String {
        let total = stage.totalValue
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: total as NSDecimalNumber) ?? "$0"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Column Header
            HStack {
                Circle()
                    .fill(Color(hex: stage.color))
                    .frame(width: 10, height: 10)

                Text(stage.name)
                    .font(.headline)

                Spacer()

                Text("\(deals.count)")
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(.quaternary, in: Capsule())
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)

            Text(totalValue)
                .font(.subheadline.monospacedDigit())
                .foregroundStyle(.secondary)
                .padding(.horizontal, 12)
                .padding(.bottom, 10)

            Divider()

            // Cards
            ScrollView(.vertical, showsIndicators: false) {
                LazyVStack(spacing: 8) {
                    ForEach(deals) { deal in
                        DealCardView(deal: deal)
                            .onTapGesture {
                                router.selectedDealID = deal.id
                            }
                            .draggable(deal.id.uuidString)
                    }
                }
                .padding(8)
            }
        }
        .frame(width: 280)
        .background {
            RoundedRectangle(cornerRadius: 10)
                .fill(isTargeted ? Color.accentColor.opacity(0.08) : Color(.controlBackgroundColor))
                .stroke(isTargeted ? Color.accentColor.opacity(0.3) : .clear, lineWidth: 2)
        }
        .dropDestination(for: String.self) { items, _ in
            guard let uuidString = items.first,
                  let dealID = UUID(uuidString: uuidString) else { return false }

            let descriptor = FetchDescriptor<Deal>(predicate: #Predicate { $0.id == dealID })
            guard let deal = try? context.fetch(descriptor).first else { return false }

            viewModel.moveDeal(deal, to: stage, context: context)
            return true
        } isTargeted: { targeted in
            isTargeted = targeted
        }
    }
}
