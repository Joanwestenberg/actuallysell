import SwiftUI
import SwiftData
import ActuallySellData

@Observable
@MainActor
final class DashboardViewModel {
    struct Metrics {
        var totalPipelineValue: Decimal = 0
        var openDeals: Int = 0
        var wonDealsThisMonth: Int = 0
        var wonValueThisMonth: Decimal = 0
        var overdueTasks: Int = 0
        var activitiesThisWeek: Int = 0
        var totalContacts: Int = 0
        var stageBreakdown: [(name: String, value: Decimal, color: String, count: Int)] = []
    }

    var metrics = Metrics()

    func refresh(context: ModelContext) {
        // Open deals & pipeline value
        let dealDescriptor = FetchDescriptor<Deal>()
        let allDeals = (try? context.fetch(dealDescriptor)) ?? []

        let openDeals = allDeals.filter { $0.isOpen }
        metrics.openDeals = openDeals.count
        metrics.totalPipelineValue = openDeals.compactMap(\.value).reduce(0, +)

        // Won this month
        let startOfMonth = Calendar.current.date(from: Calendar.current.dateComponents([.year, .month], from: .now))!
        let wonThisMonth = allDeals.filter { $0.isWon == true && ($0.closedDate ?? .distantPast) >= startOfMonth }
        metrics.wonDealsThisMonth = wonThisMonth.count
        metrics.wonValueThisMonth = wonThisMonth.compactMap(\.value).reduce(0, +)

        // Overdue tasks
        let taskDescriptor = FetchDescriptor<TaskItem>()
        let allTasks = (try? context.fetch(taskDescriptor)) ?? []
        metrics.overdueTasks = allTasks.filter { task in
            guard let due = task.dueDate, !task.isCompleted else { return false }
            return due < .now
        }.count

        // Activities this week
        let startOfWeek = Calendar.current.date(from: Calendar.current.dateComponents([.yearForWeekOfYear, .weekOfYear], from: .now))!
        let activityDescriptor = FetchDescriptor<Activity>()
        let allActivities = (try? context.fetch(activityDescriptor)) ?? []
        metrics.activitiesThisWeek = allActivities.filter { $0.occurredAt >= startOfWeek }.count

        // Contacts
        let contactDescriptor = FetchDescriptor<Contact>()
        metrics.totalContacts = (try? context.fetchCount(contactDescriptor)) ?? 0

        // Stage breakdown
        let pipelineDescriptor = FetchDescriptor<Pipeline>(predicate: #Predicate { $0.isDefault })
        if let pipeline = try? context.fetch(pipelineDescriptor).first {
            metrics.stageBreakdown = pipeline.sortedStages
                .filter { !$0.isClosedLost }
                .map { stage in
                    (name: stage.name, value: stage.totalValue, color: stage.color, count: stage.dealCount)
                }
        }
    }
}
