import Foundation
import SwiftData

public enum ActivityType: String, Codable, CaseIterable {
    case call
    case email
    case meeting
    case note
    case stageChange
    case created
    case completed

    public var icon: String {
        switch self {
        case .call: return "phone.fill"
        case .email: return "envelope.fill"
        case .meeting: return "person.2.fill"
        case .note: return "note.text"
        case .stageChange: return "arrow.right.circle.fill"
        case .created: return "plus.circle.fill"
        case .completed: return "checkmark.circle.fill"
        }
    }

    public var label: String {
        switch self {
        case .call: return "Call"
        case .email: return "Email"
        case .meeting: return "Meeting"
        case .note: return "Note"
        case .stageChange: return "Stage Change"
        case .created: return "Created"
        case .completed: return "Completed"
        }
    }
}

@Model
public final class Activity {
    public var id: UUID
    public var type: ActivityType
    public var summary: String
    public var details: String?
    public var occurredAt: Date

    public var contact: Contact?
    public var deal: Deal?
    public var company: Company?

    public init(
        type: ActivityType,
        summary: String,
        details: String? = nil,
        occurredAt: Date = .now,
        contact: Contact? = nil,
        deal: Deal? = nil,
        company: Company? = nil
    ) {
        self.id = UUID()
        self.type = type
        self.summary = summary
        self.details = details
        self.occurredAt = occurredAt
        self.contact = contact
        self.deal = deal
        self.company = company
    }
}
