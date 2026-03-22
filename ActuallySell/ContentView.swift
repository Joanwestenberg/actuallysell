import SwiftUI
import SwiftData
import ActuallySellData

struct ContentView: View {
    @State private var router = NavigationRouter()

    var body: some View {
        NavigationSplitView {
            SidebarView(router: router)
        } content: {
            Group {
                switch router.selectedSection {
                case .dashboard:
                    DashboardView()
                case .contacts:
                    ContactListView(router: router)
                case .companies:
                    CompanyListView(router: router)
                case .deals:
                    PipelineView(router: router)
                case .tasks:
                    TaskListView(router: router)
                case .notes:
                    NoteListView(router: router)
                case .none:
                    ContentUnavailableView("Select a Section", systemImage: "sidebar.left", description: Text("Choose a section from the sidebar to get started."))
                }
            }
            .frame(minWidth: 300)
        } detail: {
            DetailColumn(router: router)
        }
        .navigationSplitViewStyle(.balanced)
        .searchable(text: $router.searchText, prompt: "Search...")
        .environment(router)
        .sheet(isPresented: $router.showingNewContact) {
            ContactFormView()
        }
        .sheet(isPresented: $router.showingNewCompany) {
            CompanyFormView()
        }
        .sheet(isPresented: $router.showingNewDeal) {
            DealFormView()
        }
        .sheet(isPresented: $router.showingNewTask) {
            TaskFormView()
        }
        .sheet(isPresented: $router.showingNewNote) {
            NoteFormView()
        }
    }
}

struct DetailColumn: View {
    let router: NavigationRouter

    var body: some View {
        Group {
            if let contactID = router.selectedContactID, router.selectedSection == .contacts {
                ContactDetailView(contactID: contactID)
            } else if let companyID = router.selectedCompanyID, router.selectedSection == .companies {
                CompanyDetailView(companyID: companyID)
            } else if let dealID = router.selectedDealID, router.selectedSection == .deals {
                DealDetailView(dealID: dealID)
            } else if let taskID = router.selectedTaskID, router.selectedSection == .tasks {
                TaskDetailView(taskID: taskID)
            } else if let noteID = router.selectedNoteID, router.selectedSection == .notes {
                NoteDetailView(noteID: noteID)
            } else {
                ContentUnavailableView("No Selection", systemImage: "doc.text.magnifyingglass", description: Text("Select an item to view its details."))
            }
        }
        .frame(minWidth: 300)
    }
}
