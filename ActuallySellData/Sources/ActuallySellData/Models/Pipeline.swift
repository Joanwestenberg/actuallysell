import Foundation
import SwiftData

@Model
public final class Pipeline {
    public var id: UUID
    public var name: String
    public var isDefault: Bool
    public var sortOrder: Int

    @Relationship(deleteRule: .cascade, inverse: \DealStage.pipeline)
    public var stages: [DealStage]

    public init(name: String, isDefault: Bool = false, sortOrder: Int = 0) {
        self.id = UUID()
        self.name = name
        self.isDefault = isDefault
        self.sortOrder = sortOrder
        self.stages = []
    }

    public var sortedStages: [DealStage] {
        stages.sorted { $0.sortOrder < $1.sortOrder }
    }
}
