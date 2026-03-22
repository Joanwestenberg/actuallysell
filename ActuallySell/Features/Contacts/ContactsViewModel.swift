import SwiftUI
import SwiftData
import ActuallySellData

@Observable
@MainActor
final class ContactsViewModel {
    var sortOrder: ContactSortOrder = .name
    var filterText: String = ""

    enum ContactSortOrder: String, CaseIterable {
        case name = "Name"
        case dateAdded = "Date Added"
        case company = "Company"
    }

    func createContact(
        firstName: String,
        lastName: String,
        email: String?,
        phone: String?,
        jobTitle: String?,
        company: Company?,
        context: ModelContext
    ) {
        let contact = Contact(
            firstName: firstName,
            lastName: lastName,
            email: email,
            phone: phone,
            jobTitle: jobTitle,
            company: company
        )
        context.insert(contact)

        let activity = Activity(type: .created, summary: "Contact created", contact: contact, company: company)
        context.insert(activity)

        try? context.save()
    }

    func deleteContacts(_ contacts: [Contact], context: ModelContext) {
        for contact in contacts {
            context.delete(contact)
        }
        try? context.save()
    }
}
