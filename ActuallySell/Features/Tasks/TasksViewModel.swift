import SwiftUI
import SwiftData
import ActuallySellData

@Observable
@MainActor
final class TasksViewModel {
    var showCompleted: Bool = false
    var filterPriority: TaskPriority?

    func toggleTask(_ task: TaskItem, context: ModelContext) {
        task.toggleCompleted()
        try? context.save()
    }

    func deleteTask(_ task: TaskItem, context: ModelContext) {
        context.delete(task)
        try? context.save()
    }
}
