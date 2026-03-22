import Foundation
import SwiftData

@Model
public final class Deal {
    public var id: UUID
    public var title: String
    public var value: Decimal?
    public var currency: String
    public var probability: Int?
    public var expectedCloseDate: Date?
    public var closedDate: Date?
    public var isWon: Bool?
    public var dealNotes: String?
    public var sortOrder: Int
    public var createdAt: Date
    public var updatedAt: Date

    public var stage: DealStage?
    public var pipeline: Pipeline?
    public var company: Company?
    public var contacts: [Contact]

    @Relationship(deleteRule: .cascade, inverse: \TaskItem.deal)
    public var tasks: [TaskItem]

    @Relationship(deleteRule: .cascade, inverse: \Note.deal)
    public var notes: [Note]

    @Relationship(deleteRule: .cascade, inverse: \Activity.deal)
    public var activities: [Activity]

    public var tags: [Tag]

    public init(
        title: String,
        value: Decimal? = nil,
        currency: String = "USD",
        probability: Int? = nil,
        expectedCloseDate: Date? = nil,
        stage: DealStage? = nil,
        pipeline: Pipeline? = nil,
        company: Company? = nil
    ) {
        self.id = UUID()
        self.title = title
        self.value = value
        self.currency = currency
        self.probability = probability
        self.expectedCloseDate = expectedCloseDate
        self.closedDate = nil
        self.isWon = nil
        self.dealNotes = nil
        self.sortOrder = 0
        self.createdAt = .now
        self.updatedAt = .now
        self.stage = stage
        self.pipeline = pipeline
        self.company = company
        self.contacts = []
        self.tasks = []
        self.notes = []
        self.activities = []
        self.tags = []
    }

    public var formattedValue: String {
        guard let value else { return "—" }
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        return formatter.string(from: value as NSDecimalNumber) ?? "—"
    }

    public var isOpen: Bool {
        isWon == nil
    }
}
