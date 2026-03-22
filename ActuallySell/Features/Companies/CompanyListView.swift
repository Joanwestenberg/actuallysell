import SwiftUI
import SwiftData
import ActuallySellData

struct CompanyListView: View {
    @Bindable var router: NavigationRouter
    @Environment(\.modelContext) private var context
    @Query(sort: \Company.name) private var companies: [Company]
    @State private var viewModel = CompaniesViewModel()

    private var filteredCompanies: [Company] {
        let searchText = router.searchText.lowercased()
        guard !searchText.isEmpty else { return companies }
        return companies.filter { company in
            company.name.lowercased().contains(searchText) ||
            (company.industry?.lowercased().contains(searchText) ?? false) ||
            (company.domain?.lowercased().contains(searchText) ?? false)
        }
    }

    var body: some View {
        List(selection: $router.selectedCompanyID) {
            ForEach(filteredCompanies) { company in
                CompanyRow(company: company)
                    .tag(company.id)
            }
            .onDelete { offsets in
                let toDelete = offsets.map { filteredCompanies[$0] }
                viewModel.deleteCompanies(toDelete, context: context)
            }
        }
        .navigationTitle("Companies")
        .overlay {
            if filteredCompanies.isEmpty {
                ContentUnavailableView {
                    Label("No Companies", systemImage: "building.2")
                } description: {
                    Text("Add your first company to get started.")
                } actions: {
                    Button("Add Company") {
                        router.showingNewCompany = true
                    }
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    router.showingNewCompany = true
                } label: {
                    Label("Add Company", systemImage: "plus")
                }
            }
        }
    }
}

struct CompanyRow: View {
    let company: Company

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "building.2.fill")
                .font(.title2)
                .foregroundStyle(.blue)
                .frame(width: 36, height: 36)

            VStack(alignment: .leading, spacing: 2) {
                Text(company.name)
                    .font(.headline)

                HStack(spacing: 8) {
                    if let industry = company.industry {
                        Text(industry)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    if !company.contacts.isEmpty {
                        Text("\(company.contacts.count) contacts")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                }
            }

            Spacer()

            if company.totalDealValue > 0 {
                let formatter = NumberFormatter()
                let formatted = {
                    formatter.numberStyle = .currency
                    formatter.currencyCode = "USD"
                    formatter.maximumFractionDigits = 0
                    return formatter.string(from: company.totalDealValue as NSDecimalNumber) ?? ""
                }()
                Text(formatted)
                    .font(.body.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}
