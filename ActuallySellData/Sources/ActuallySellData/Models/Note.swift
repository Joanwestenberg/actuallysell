import Foundation
import SwiftData

@Model
public final class Note {
    public var id: UUID
    public var title: String
    public var body: String
    public var createdAt: Date
    public var updatedAt: Date

    public var contact: Contact?
    public var company: Company?
    public var deal: Deal?

    public init(
        title: String = "",
        body: String = "",
        contact: Contact? = nil,
        company: Company? = nil,
        deal: Deal? = nil
    ) {
        self.id = UUID()
        self.title = title
        self.body = body
        self.createdAt = .now
        self.updatedAt = .now
        self.contact = contact
        self.company = company
        self.deal = deal
    }
}
