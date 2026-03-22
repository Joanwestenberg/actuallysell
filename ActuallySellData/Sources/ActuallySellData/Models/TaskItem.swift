import Foundation
import SwiftData

public enum TaskPriority: String, Codable, CaseIterable, Comparable {
    case low
    case medium
    case high

    public var label: String { rawValue.capitalized }

    public var icon: String {
        switch self {
        case .low: return "arrow.down"
        case .medium: return "minus"
        case .high: return "arrow.up"
        }
    }

    public var color: String {
        switch self {
        case .low: return "#22C55E"
        case .medium: return "#F59E0B"
        case .high: return "#EF4444"
        }
    }

    public static func < (lhs: TaskPriority, rhs: TaskPriority) -> Bool {
        let order: [TaskPriority] = [.low, .medium, .high]
        return order.firstIndex(of: lhs)! < order.firstIndex(of: rhs)!
    }
}

@Model
public final class TaskItem {
    public var id: UUID
    public var title: String
    public var details: String?
    public var dueDate: Date?
    public var isCompleted: Bool
    public var completedAt: Date?
    public var priority: TaskPriority
    public var createdAt: Date
    public var updatedAt: Date

    public var contact: Contact?
    public var deal: Deal?
    public var tags: [Tag]

    public init(
        title: String,
        details: String? = nil,
        dueDate: Date? = nil,
        priority: TaskPriority = .medium,
        contact: Contact? = nil,
        deal: Deal? = nil
    ) {
        self.id = UUID()
        self.title = title
        self.details = details
        self.dueDate = dueDate
        self.isCompleted = false
        self.completedAt = nil
        self.priority = priority
        self.createdAt = .now
        self.updatedAt = .now
        self.contact = contact
        self.deal = deal
        self.tags = []
    }

    public func toggleCompleted() {
        isCompleted.toggle()
        completedAt = isCompleted ? .now : nil
        updatedAt = .now
    }
}
