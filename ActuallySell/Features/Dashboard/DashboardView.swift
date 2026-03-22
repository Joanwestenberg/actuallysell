import SwiftUI
import SwiftData
import Charts
import ActuallySellData

struct DashboardView: View {
    @Environment(\.modelContext) private var context
    @State private var viewModel = DashboardViewModel()

    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible()),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text("Dashboard")
                    .font(.largeTitle.bold())
                    .padding(.bottom, 4)

                // Metric Cards
                LazyVGrid(columns: columns, spacing: 16) {
                    MetricCardView(
                        title: "Pipeline Value",
                        value: formatCurrency(viewModel.metrics.totalPipelineValue),
                        icon: "dollarsign.circle.fill",
                        color: .blue
                    )

                    MetricCardView(
                        title: "Open Deals",
                        value: "\(viewModel.metrics.openDeals)",
                        icon: "rectangle.split.3x1.fill",
                        color: .purple
                    )

                    MetricCardView(
                        title: "Won This Month",
                        value: formatCurrency(viewModel.metrics.wonValueThisMonth),
                        subtitle: "\(viewModel.metrics.wonDealsThisMonth) deals",
                        icon: "trophy.fill",
                        color: .green
                    )

                    MetricCardView(
                        title: "Overdue Tasks",
                        value: "\(viewModel.metrics.overdueTasks)",
                        icon: "exclamationmark.circle.fill",
                        color: viewModel.metrics.overdueTasks > 0 ? .red : .gray
                    )
                }

                // Secondary metrics
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                    MetricCardView(
                        title: "Total Contacts",
                        value: "\(viewModel.metrics.totalContacts)",
                        icon: "person.crop.circle.fill",
                        color: .orange
                    )

                    MetricCardView(
                        title: "Activities This Week",
                        value: "\(viewModel.metrics.activitiesThisWeek)",
                        icon: "bolt.fill",
                        color: .cyan
                    )
                }

                // Pipeline Chart
                if !viewModel.metrics.stageBreakdown.isEmpty {
                    GroupBox("Pipeline Breakdown") {
                        Chart {
                            ForEach(viewModel.metrics.stageBreakdown, id: \.name) { stage in
                                BarMark(
                                    x: .value("Stage", stage.name),
                                    y: .value("Value", NSDecimalNumber(decimal: stage.value).doubleValue)
                                )
                                .foregroundStyle(Color(hex: stage.color))
                                .annotation(position: .top) {
                                    if stage.count > 0 {
                                        Text("\(stage.count)")
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                        .chartYAxis {
                            AxisMarks(position: .leading) { value in
                                AxisGridLine()
                                AxisValueLabel {
                                    if let doubleVal = value.as(Double.self) {
                                        Text(formatCompactCurrency(doubleVal))
                                    }
                                }
                            }
                        }
                        .frame(height: 250)
                        .padding(.top, 8)
                    }
                }

                Spacer()
            }
            .padding(24)
        }
        .onAppear {
            viewModel.refresh(context: context)
        }
    }

    private func formatCurrency(_ value: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: value as NSDecimalNumber) ?? "$0"
    }

    private func formatCompactCurrency(_ value: Double) -> String {
        if value >= 1000 {
            return "$\(Int(value / 1000))k"
        }
        return "$\(Int(value))"
    }
}
