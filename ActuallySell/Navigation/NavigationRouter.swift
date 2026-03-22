import SwiftUI
import SwiftData

@Observable
final class NavigationRouter {
    var selectedSection: SidebarSection? = .dashboard
    var selectedContactID: UUID?
    var selectedCompanyID: UUID?
    var selectedDealID: UUID?
    var selectedTaskID: UUID?
    var selectedNoteID: UUID?
    var searchText: String = ""
    var isInspectorVisible: Bool = true
    var showingQuickAdd: Bool = false
    var showingNewContact: Bool = false
    var showingNewCompany: Bool = false
    var showingNewDeal: Bool = false
    var showingNewTask: Bool = false
    var showingNewNote: Bool = false

    func navigateTo(_ section: SidebarSection) {
        selectedSection = section
    }

    func showNewItemSheet() {
        guard let section = selectedSection else { return }
        switch section {
        case .contacts: showingNewContact = true
        case .companies: showingNewCompany = true
        case .deals: showingNewDeal = true
        case .tasks: showingNewTask = true
        case .notes: showingNewNote = true
        case .dashboard: showingQuickAdd = true
        }
    }
}
