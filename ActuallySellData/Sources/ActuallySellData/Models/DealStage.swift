import Foundation
import SwiftData

@Model
public final class DealStage {
    public var id: UUID
    public var name: String
    public var sortOrder: Int
    public var color: String
    public var isClosedWon: Bool
    public var isClosedLost: Bool

    public var pipeline: Pipeline?

    @Relationship(inverse: \Deal.stage)
    public var deals: [Deal]

    public init(
        name: String,
        sortOrder: Int,
        color: String = "#6366F1",
        isClosedWon: Bool = false,
        isClosedLost: Bool = false,
        pipeline: Pipeline? = nil
    ) {
        self.id = UUID()
        self.name = name
        self.sortOrder = sortOrder
        self.color = color
        self.isClosedWon = isClosedWon
        self.isClosedLost = isClosedLost
        self.pipeline = pipeline
        self.deals = []
    }

    public var dealCount: Int { deals.count }

    public var totalValue: Decimal {
        deals.compactMap(\.value).reduce(0, +)
    }
}
