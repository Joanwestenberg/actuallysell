import SwiftUI
import SwiftData
import ActuallySellData

struct TaskListView: View {
    @Bindable var router: NavigationRouter
    @Environment(\.modelContext) private var context
    @Query(sort: \TaskItem.dueDate) private var allTasks: [TaskItem]
    @State private var viewModel = TasksViewModel()

    private var filteredTasks: [TaskItem] {
        var tasks = allTasks
        if !viewModel.showCompleted {
            tasks = tasks.filter { !$0.isCompleted }
        }
        if let priority = viewModel.filterPriority {
            tasks = tasks.filter { $0.priority == priority }
        }
        let searchText = router.searchText.lowercased()
        if !searchText.isEmpty {
            tasks = tasks.filter { $0.title.lowercased().contains(searchText) }
        }
        return tasks
    }

    private var overdueTasks: [TaskItem] {
        filteredTasks.filter { task in
            guard let dueDate = task.dueDate, !task.isCompleted else { return false }
            return Calendar.current.startOfDay(for: dueDate) < Calendar.current.startOfDay(for: .now)
        }
    }

    private var todayTasks: [TaskItem] {
        filteredTasks.filter { task in
            guard let dueDate = task.dueDate else { return false }
            return Calendar.current.isDateInToday(dueDate)
        }
    }

    private var upcomingTasks: [TaskItem] {
        filteredTasks.filter { task in
            guard let dueDate = task.dueDate, !task.isCompleted else { return false }
            return dueDate > .now && !Calendar.current.isDateInToday(dueDate)
        }
    }

    private var noDueDateTasks: [TaskItem] {
        filteredTasks.filter { $0.dueDate == nil }
    }

    var body: some View {
        List(selection: $router.selectedTaskID) {
            if !overdueTasks.isEmpty {
                Section("Overdue") {
                    ForEach(overdueTasks) { task in
                        TaskRow(task: task, viewModel: viewModel)
                            .tag(task.id)
                    }
                }
            }

            if !todayTasks.isEmpty {
                Section("Today") {
                    ForEach(todayTasks) { task in
                        TaskRow(task: task, viewModel: viewModel)
                            .tag(task.id)
                    }
                }
            }

            if !upcomingTasks.isEmpty {
                Section("Upcoming") {
                    ForEach(upcomingTasks) { task in
                        TaskRow(task: task, viewModel: viewModel)
                            .tag(task.id)
                    }
                }
            }

            if !noDueDateTasks.isEmpty {
                Section("No Due Date") {
                    ForEach(noDueDateTasks) { task in
                        TaskRow(task: task, viewModel: viewModel)
                            .tag(task.id)
                    }
                }
            }
        }
        .navigationTitle("Tasks")
        .overlay {
            if filteredTasks.isEmpty {
                ContentUnavailableView {
                    Label("No Tasks", systemImage: "checkmark.circle")
                } description: {
                    Text(viewModel.showCompleted ? "No tasks found." : "All caught up! No pending tasks.")
                } actions: {
                    Button("Add Task") {
                        router.showingNewTask = true
                    }
                }
            }
        }
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Toggle(isOn: $viewModel.showCompleted) {
                    Label("Show Completed", systemImage: "eye")
                }

                Button {
                    router.showingNewTask = true
                } label: {
                    Label("Add Task", systemImage: "plus")
                }
            }
        }
    }
}

struct TaskRow: View {
    let task: TaskItem
    let viewModel: TasksViewModel
    @Environment(\.modelContext) private var context

    var body: some View {
        HStack(spacing: 10) {
            Button {
                viewModel.toggleTask(task, context: context)
            } label: {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(task.isCompleted ? .green : .secondary)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 2) {
                Text(task.title)
                    .font(.body)
                    .strikethrough(task.isCompleted)
                    .foregroundStyle(task.isCompleted ? .secondary : .primary)

                HStack(spacing: 8) {
                    if let contact = task.contact {
                        Label(contact.fullName, systemImage: "person")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    if let deal = task.deal {
                        Label(deal.title, systemImage: "dollarsign.circle")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Spacer()

            Image(systemName: task.priority.icon)
                .foregroundStyle(Color(hex: task.priority.color))
                .font(.caption)

            if let dueDate = task.dueDate {
                Text(dueDate, style: .relative)
                    .font(.caption)
                    .foregroundStyle(dueDate < .now && !task.isCompleted ? .red : .secondary)
            }
        }
        .padding(.vertical, 2)
    }
}
