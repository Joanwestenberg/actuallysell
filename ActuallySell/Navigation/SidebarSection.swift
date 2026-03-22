import SwiftUI

enum SidebarSection: String, CaseIterable, Identifiable {
    case dashboard
    case contacts
    case companies
    case deals
    case tasks
    case notes

    var id: String { rawValue }

    var label: String {
        switch self {
        case .dashboard: return "Dashboard"
        case .contacts: return "Contacts"
        case .companies: return "Companies"
        case .deals: return "Deals"
        case .tasks: return "Tasks"
        case .notes: return "Notes"
        }
    }

    var icon: String {
        switch self {
        case .dashboard: return "square.grid.2x2"
        case .contacts: return "person.crop.circle"
        case .companies: return "building.2"
        case .deals: return "dollarsign.circle"
        case .tasks: return "checkmark.circle"
        case .notes: return "note.text"
        }
    }
}
