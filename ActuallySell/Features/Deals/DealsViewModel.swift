import SwiftUI
import SwiftData
import ActuallySellData

@Observable
@MainActor
final class DealsViewModel {
    var selectedPipelineID: UUID?
    var viewMode: ViewMode = .board

    enum ViewMode: String, CaseIterable {
        case board = "Board"
        case list = "List"

        var icon: String {
            switch self {
            case .board: return "rectangle.split.3x1"
            case .list: return "list.bullet"
            }
        }
    }

    func moveDeal(_ deal: Deal, to stage: DealStage, context: ModelContext) {
        let oldStageName = deal.stage?.name ?? "None"
        deal.stage = stage
        deal.updatedAt = .now

        if stage.isClosedWon {
            deal.isWon = true
            deal.closedDate = .now
        } else if stage.isClosedLost {
            deal.isWon = false
            deal.closedDate = .now
        } else {
            deal.isWon = nil
            deal.closedDate = nil
        }

        let activity = Activity(
            type: .stageChange,
            summary: "Moved from \(oldStageName) to \(stage.name)",
            deal: deal,
            company: deal.company
        )
        context.insert(activity)
        try? context.save()
    }

    func deleteDeal(_ deal: Deal, context: ModelContext) {
        context.delete(deal)
        try? context.save()
    }
}
