import Foundation
import SwiftData

@Model
public final class Company {
    public var id: UUID
    public var name: String
    public var domain: String?
    public var phone: String?
    public var address: String?
    public var industry: String?
    public var notes: String?
    public var createdAt: Date
    public var updatedAt: Date

    @Relationship(deleteRule: .nullify, inverse: \Contact.company)
    public var contacts: [Contact]

    @Relationship(deleteRule: .nullify, inverse: \Deal.company)
    public var deals: [Deal]

    @Relationship(inverse: \Activity.company)
    public var activities: [Activity]

    public var tags: [Tag]

    public init(
        name: String,
        domain: String? = nil,
        phone: String? = nil,
        address: String? = nil,
        industry: String? = nil,
        notes: String? = nil
    ) {
        self.id = UUID()
        self.name = name
        self.domain = domain
        self.phone = phone
        self.address = address
        self.industry = industry
        self.notes = notes
        self.createdAt = .now
        self.updatedAt = .now
        self.contacts = []
        self.deals = []
        self.activities = []
        self.tags = []
    }

    public var totalDealValue: Decimal {
        deals.compactMap(\.value).reduce(0, +)
    }
}
