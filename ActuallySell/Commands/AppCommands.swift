import SwiftUI

struct AppCommands: Commands {
    var body: some Commands {
        CommandGroup(after: .newItem) {
            Button("New Contact") {
                NotificationCenter.default.post(name: .newContact, object: nil)
            }
            .keyboardShortcut("1", modifiers: [.command, .shift])

            Button("New Company") {
                NotificationCenter.default.post(name: .newCompany, object: nil)
            }
            .keyboardShortcut("2", modifiers: [.command, .shift])

            Button("New Deal") {
                NotificationCenter.default.post(name: .newDeal, object: nil)
            }
            .keyboardShortcut("3", modifiers: [.command, .shift])

            Button("New Task") {
                NotificationCenter.default.post(name: .newTask, object: nil)
            }
            .keyboardShortcut("4", modifiers: [.command, .shift])

            Button("New Note") {
                NotificationCenter.default.post(name: .newNote, object: nil)
            }
            .keyboardShortcut("5", modifiers: [.command, .shift])

            Divider()
        }

        CommandGroup(after: .sidebar) {
            Button("Toggle Inspector") {
                NotificationCenter.default.post(name: .toggleInspector, object: nil)
            }
            .keyboardShortcut("i", modifiers: [.command])

            Divider()

            Button("Dashboard") {
                NotificationCenter.default.post(name: .navigateToSection, object: SidebarSection.dashboard)
            }
            .keyboardShortcut("1", modifiers: .command)

            Button("Contacts") {
                NotificationCenter.default.post(name: .navigateToSection, object: SidebarSection.contacts)
            }
            .keyboardShortcut("2", modifiers: .command)

            Button("Companies") {
                NotificationCenter.default.post(name: .navigateToSection, object: SidebarSection.companies)
            }
            .keyboardShortcut("3", modifiers: .command)

            Button("Deals") {
                NotificationCenter.default.post(name: .navigateToSection, object: SidebarSection.deals)
            }
            .keyboardShortcut("4", modifiers: .command)

            Button("Tasks") {
                NotificationCenter.default.post(name: .navigateToSection, object: SidebarSection.tasks)
            }
            .keyboardShortcut("5", modifiers: .command)

            Button("Notes") {
                NotificationCenter.default.post(name: .navigateToSection, object: SidebarSection.notes)
            }
            .keyboardShortcut("6", modifiers: .command)
        }
    }
}

extension Notification.Name {
    static let newContact = Notification.Name("newContact")
    static let newCompany = Notification.Name("newCompany")
    static let newDeal = Notification.Name("newDeal")
    static let newTask = Notification.Name("newTask")
    static let newNote = Notification.Name("newNote")
    static let toggleInspector = Notification.Name("toggleInspector")
    static let navigateToSection = Notification.Name("navigateToSection")
}
