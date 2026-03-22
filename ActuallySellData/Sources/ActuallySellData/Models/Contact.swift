import Foundation
import SwiftData

@Model
public final class Contact {
    public var id: UUID
    public var firstName: String
    public var lastName: String
    public var email: String?
    public var phone: String?
    public var jobTitle: String?
    public var address: String?
    public var contactNotes: String?
    public var createdAt: Date
    public var updatedAt: Date

    public var company: Company?
    public var deals: [Deal]

    @Relationship(deleteRule: .cascade, inverse: \TaskItem.contact)
    public var tasks: [TaskItem]

    @Relationship(deleteRule: .cascade, inverse: \Note.contact)
    public var notes: [Note]

    @Relationship(deleteRule: .cascade, inverse: \Activity.contact)
    public var activities: [Activity]

    public var tags: [Tag]

    public init(
        firstName: String,
        lastName: String,
        email: String? = nil,
        phone: String? = nil,
        jobTitle: String? = nil,
        address: String? = nil,
        contactNotes: String? = nil,
        company: Company? = nil
    ) {
        self.id = UUID()
        self.firstName = firstName
        self.lastName = lastName
        self.email = email
        self.phone = phone
        self.jobTitle = jobTitle
        self.address = address
        self.contactNotes = contactNotes
        self.createdAt = .now
        self.updatedAt = .now
        self.company = company
        self.deals = []
        self.tasks = []
        self.notes = []
        self.activities = []
        self.tags = []
    }

    public var fullName: String {
        "\(firstName) \(lastName)"
    }

    public var initials: String {
        let f = firstName.prefix(1).uppercased()
        let l = lastName.prefix(1).uppercased()
        return "\(f)\(l)"
    }
}
