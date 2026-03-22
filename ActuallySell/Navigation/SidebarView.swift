import SwiftUI
import SwiftData
import ActuallySellData

struct SidebarView: View {
    @Bindable var router: NavigationRouter
    @Query(filter: #Predicate<TaskItem> { !$0.isCompleted }) private var pendingTasks: [TaskItem]

    var body: some View {
        List(selection: $router.selectedSection) {
            Section("Overview") {
                Label(SidebarSection.dashboard.label, systemImage: SidebarSection.dashboard.icon)
                    .tag(SidebarSection.dashboard)
            }

            Section("CRM") {
                ForEach([SidebarSection.contacts, .companies, .deals], id: \.self) { section in
                    Label(section.label, systemImage: section.icon)
                        .tag(section)
                }
            }

            Section("Productivity") {
                Label(SidebarSection.tasks.label, systemImage: SidebarSection.tasks.icon)
                    .badge(pendingTasks.count)
                    .tag(SidebarSection.tasks)

                Label(SidebarSection.notes.label, systemImage: SidebarSection.notes.icon)
                    .tag(SidebarSection.notes)
            }
        }
        .listStyle(.sidebar)
        .navigationTitle("ActuallySell")
        .frame(minWidth: 180)
    }
}
