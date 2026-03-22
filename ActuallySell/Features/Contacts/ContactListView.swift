import SwiftUI
import SwiftData
import ActuallySellData

struct ContactListView: View {
    @Bindable var router: NavigationRouter
    @Environment(\.modelContext) private var context
    @Query(sort: \Contact.lastName) private var contacts: [Contact]
    @State private var viewModel = ContactsViewModel()

    private var filteredContacts: [Contact] {
        let searchText = router.searchText.lowercased()
        guard !searchText.isEmpty else { return contacts }
        return contacts.filter { contact in
            contact.fullName.lowercased().contains(searchText) ||
            (contact.email?.lowercased().contains(searchText) ?? false) ||
            (contact.company?.name.lowercased().contains(searchText) ?? false)
        }
    }

    var body: some View {
        List(selection: $router.selectedContactID) {
            ForEach(filteredContacts) { contact in
                ContactRow(contact: contact)
                    .tag(contact.id)
            }
            .onDelete { offsets in
                let toDelete = offsets.map { filteredContacts[$0] }
                viewModel.deleteContacts(toDelete, context: context)
            }
        }
        .navigationTitle("Contacts")
        .overlay {
            if filteredContacts.isEmpty {
                ContentUnavailableView {
                    Label("No Contacts", systemImage: "person.crop.circle")
                } description: {
                    Text("Add your first contact to get started.")
                } actions: {
                    Button("Add Contact") {
                        router.showingNewContact = true
                    }
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    router.showingNewContact = true
                } label: {
                    Label("Add Contact", systemImage: "plus")
                }
            }
        }
    }
}

struct ContactRow: View {
    let contact: Contact

    var body: some View {
        HStack(spacing: 12) {
            InitialsAvatar(initials: contact.initials, size: 36)

            VStack(alignment: .leading, spacing: 2) {
                Text(contact.fullName)
                    .font(.headline)

                if let company = contact.company {
                    Text(company.name)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            if let email = contact.email {
                Text(email)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 4)
    }
}

struct InitialsAvatar: View {
    let initials: String
    var size: CGFloat = 36
    var color: Color = .accentColor

    var body: some View {
        Text(initials)
            .font(.system(size: size * 0.4, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(color.gradient, in: Circle())
    }
}
