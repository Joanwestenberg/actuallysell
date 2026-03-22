import SwiftUI
import SwiftData
import ActuallySellData

struct TaskDetailView: View {
    let taskID: UUID
    @Environment(\.modelContext) private var context
    @Query private var tasks: [TaskItem]

    private var task: TaskItem? {
        tasks.first { $0.id == taskID }
    }

    var body: some View {
        if let task {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    HStack(spacing: 16) {
                        Button {
                            task.toggleCompleted()
                            try? context.save()
                        } label: {
                            Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                                .font(.system(size: 32))
                                .foregroundStyle(task.isCompleted ? .green : .secondary)
                        }
                        .buttonStyle(.plain)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(task.title)
                                .font(.title)
                                .fontWeight(.bold)
                                .strikethrough(task.isCompleted)

                            HStack(spacing: 12) {
                                Label(task.priority.label, systemImage: task.priority.icon)
                                    .font(.subheadline)
                                    .foregroundStyle(Color(hex: task.priority.color))

                                if task.isCompleted {
                                    Text("Completed")
                                        .font(.subheadline)
                                        .foregroundStyle(.green)
                                }
                            }
                        }

                        Spacer()
                    }

                    // Info
                    GroupBox("Details") {
                        VStack(alignment: .leading, spacing: 12) {
                            if let dueDate = task.dueDate {
                                InfoRow(icon: "calendar", label: "Due Date", value: dueDate.formatted(date: .long, time: .omitted))
                            }
                            if let completedAt = task.completedAt {
                                InfoRow(icon: "checkmark.circle", label: "Completed", value: completedAt.formatted(date: .long, time: .shortened))
                            }
                            InfoRow(icon: "clock", label: "Created", value: task.createdAt.formatted(date: .long, time: .shortened))
                        }
                        .padding(.vertical, 4)
                    }

                    // Linked Items
                    if task.contact != nil || task.deal != nil {
                        GroupBox("Linked To") {
                            VStack(alignment: .leading, spacing: 8) {
                                if let contact = task.contact {
                                    HStack {
                                        InitialsAvatar(initials: contact.initials, size: 24)
                                        Text(contact.fullName)
                                    }
                                }
                                if let deal = task.deal {
                                    HStack {
                                        Image(systemName: "dollarsign.circle.fill")
                                            .foregroundStyle(.green)
                                        Text(deal.title)
                                        Spacer()
                                        Text(deal.formattedValue)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }

                    if let details = task.details, !details.isEmpty {
                        GroupBox("Notes") {
                            Text(details)
                                .padding(.vertical, 4)
                        }
                    }

                    Spacer()
                }
                .padding(24)
            }
        } else {
            ContentUnavailableView("Task Not Found", systemImage: "checkmark.circle.badge.questionmark")
        }
    }
}
