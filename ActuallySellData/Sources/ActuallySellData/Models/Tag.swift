import Foundation
import SwiftData

@Model
public final class Tag {
    public var id: UUID
    @Attribute(.unique) public var name: String
    public var color: String

    @Relationship(inverse: \Contact.tags) public var contacts: [Contact]
    @Relationship(inverse: \Company.tags) public var companies: [Company]
    @Relationship(inverse: \Deal.tags) public var deals: [Deal]
    @Relationship(inverse: \TaskItem.tags) public var tasks: [TaskItem]

    public init(name: String, color: String = "#6366F1") {
        self.id = UUID()
        self.name = name
        self.color = color
        self.contacts = []
        self.companies = []
        self.deals = []
        self.tasks = []
    }
}
