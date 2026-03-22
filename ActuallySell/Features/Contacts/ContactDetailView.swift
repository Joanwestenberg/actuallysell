import SwiftUI
import SwiftData
import ActuallySellData

struct ContactDetailView: View {
    let contactID: UUID
    @Environment(\.modelContext) private var context
    @Query private var contacts: [Contact]

    private var contact: Contact? {
        contacts.first { $0.id == contactID }
    }

    var body: some View {
        if let contact {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    HStack(spacing: 16) {
                        InitialsAvatar(initials: contact.initials, size: 64)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(contact.fullName)
                                .font(.title)
                                .fontWeight(.bold)

                            if let jobTitle = contact.jobTitle {
                                Text(jobTitle)
                                    .font(.title3)
                                    .foregroundStyle(.secondary)
                            }

                            if let company = contact.company {
                                Text(company.name)
                                    .font(.subheadline)
                                    .foregroundStyle(.blue)
                            }
                        }

                        Spacer()
                    }
                    .padding(.bottom, 8)

                    // Contact Info
                    GroupBox("Contact Information") {
                        VStack(alignment: .leading, spacing: 12) {
                            if let email = contact.email {
                                InfoRow(icon: "envelope", label: "Email", value: email)
                            }
                            if let phone = contact.phone {
                                InfoRow(icon: "phone", label: "Phone", value: phone)
                            }
                            if let address = contact.address {
                                InfoRow(icon: "mappin", label: "Address", value: address)
                            }
                        }
                        .padding(.vertical, 4)
                    }

                    // Deals
                    if !contact.deals.isEmpty {
                        GroupBox("Deals (\(contact.deals.count))") {
                            VStack(alignment: .leading, spacing: 8) {
                                ForEach(contact.deals) { deal in
                                    HStack {
                                        Image(systemName: "dollarsign.circle.fill")
                                            .foregroundStyle(.green)
                                        Text(deal.title)
                                            .font(.body)
                                        Spacer()
                                        Text(deal.formattedValue)
                                            .font(.body.monospacedDigit())
                                            .foregroundStyle(.secondary)
                                        if let stage = deal.stage {
                                            Text(stage.name)
                                                .font(.caption)
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 2)
                                                .background(Color(hex: stage.color).opacity(0.2), in: Capsule())
                                        }
                                    }
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }

                    // Tasks
                    if !contact.tasks.isEmpty {
                        GroupBox("Tasks (\(contact.tasks.count))") {
                            VStack(alignment: .leading, spacing: 8) {
                                ForEach(contact.tasks) { task in
                                    HStack {
                                        Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                                            .foregroundStyle(task.isCompleted ? .green : .secondary)
                                        Text(task.title)
                                            .strikethrough(task.isCompleted)
                                        Spacer()
                                        if let dueDate = task.dueDate {
                                            Text(dueDate, style: .relative)
                                                .font(.caption)
                                                .foregroundStyle(dueDate < .now && !task.isCompleted ? .red : .secondary)
                                        }
                                    }
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }

                    // Activity Timeline
                    if !contact.activities.isEmpty {
                        GroupBox("Activity") {
                            ActivityTimelineView(activities: contact.activities.sorted { $0.occurredAt > $1.occurredAt })
                        }
                    }

                    // Notes
                    if let notes = contact.contactNotes, !notes.isEmpty {
                        GroupBox("Notes") {
                            Text(notes)
                                .font(.body)
                                .padding(.vertical, 4)
                        }
                    }

                    Spacer()
                }
                .padding(24)
            }
        } else {
            ContentUnavailableView("Contact Not Found", systemImage: "person.crop.circle.badge.questionmark")
        }
    }
}

struct InfoRow: View {
    let icon: String
    let label: String
    let value: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .frame(width: 20)
                .foregroundStyle(.secondary)
            VStack(alignment: .leading) {
                Text(label)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                Text(value)
                    .font(.body)
                    .textSelection(.enabled)
            }
        }
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 128, 128, 128)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
