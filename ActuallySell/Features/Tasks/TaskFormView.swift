import SwiftUI
import SwiftData
import ActuallySellData

struct TaskFormView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Contact.lastName) private var contacts: [Contact]
    @Query(sort: \Deal.title) private var deals: [Deal]

    var existingTask: TaskItem?

    @State private var title = ""
    @State private var details = ""
    @State private var hasDueDate = false
    @State private var dueDate = Date.now.addingTimeInterval(24 * 60 * 60)
    @State private var priority: TaskPriority = .medium
    @State private var selectedContact: Contact?
    @State private var selectedDeal: Deal?

    private var isEditing: Bool { existingTask != nil }
    private var isValid: Bool { !title.isEmpty }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(isEditing ? "Edit Task" : "New Task")
                    .font(.headline)
                Spacer()
                Button("Cancel") { dismiss() }
                    .keyboardShortcut(.cancelAction)
            }
            .padding()

            Divider()

            Form {
                Section("Task") {
                    TextField("Task Title", text: $title)
                    TextField("Details", text: $details, axis: .vertical)
                        .lineLimit(2...4)
                }

                Section("Schedule") {
                    Toggle("Due Date", isOn: $hasDueDate)
                    if hasDueDate {
                        DatePicker("Date", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])
                    }

                    Picker("Priority", selection: $priority) {
                        ForEach(TaskPriority.allCases, id: \.self) { p in
                            Label(p.label, systemImage: p.icon).tag(p)
                        }
                    }
                }

                Section("Link To") {
                    Picker("Contact", selection: $selectedContact) {
                        Text("None").tag(nil as Contact?)
                        ForEach(contacts) { contact in
                            Text(contact.fullName).tag(contact as Contact?)
                        }
                    }

                    Picker("Deal", selection: $selectedDeal) {
                        Text("None").tag(nil as Deal?)
                        ForEach(deals) { deal in
                            Text(deal.title).tag(deal as Deal?)
                        }
                    }
                }
            }
            .formStyle(.grouped)

            Divider()

            HStack {
                Spacer()
                Button("Save") { save() }
                    .keyboardShortcut(.defaultAction)
                    .disabled(!isValid)
            }
            .padding()
        }
        .frame(width: 450, height: 480)
        .onAppear { loadExisting() }
    }

    private func loadExisting() {
        guard let task = existingTask else { return }
        title = task.title
        details = task.details ?? ""
        if let due = task.dueDate {
            hasDueDate = true
            dueDate = due
        }
        priority = task.priority
        selectedContact = task.contact
        selectedDeal = task.deal
    }

    private func save() {
        if let task = existingTask {
            task.title = title
            task.details = details.isEmpty ? nil : details
            task.dueDate = hasDueDate ? dueDate : nil
            task.priority = priority
            task.contact = selectedContact
            task.deal = selectedDeal
            task.updatedAt = .now
        } else {
            let task = TaskItem(
                title: title,
                details: details.isEmpty ? nil : details,
                dueDate: hasDueDate ? dueDate : nil,
                priority: priority,
                contact: selectedContact,
                deal: selectedDeal
            )
            context.insert(task)
        }

        try? context.save()
        dismiss()
    }
}
