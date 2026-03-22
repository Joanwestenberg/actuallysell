import SwiftUI
import SwiftData
import ActuallySellData

@Observable
@MainActor
final class CompaniesViewModel {
    var sortOrder: CompanySortOrder = .name

    enum CompanySortOrder: String, CaseIterable {
        case name = "Name"
        case dateAdded = "Date Added"
        case industry = "Industry"
        case dealValue = "Deal Value"
    }

    func deleteCompanies(_ companies: [Company], context: ModelContext) {
        for company in companies {
            context.delete(company)
        }
        try? context.save()
    }
}
