import SwiftUI
import SwiftData
import ActuallySellData

struct DealDetailView: View {
    let dealID: UUID
    @Environment(\.modelContext) private var context
    @Query private var deals: [Deal]

    private var deal: Deal? {
        deals.first { $0.id == dealID }
    }

    var body: some View {
        if let deal {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    HStack(spacing: 16) {
                        Image(systemName: "dollarsign.circle.fill")
                            .font(.system(size: 40))
                            .foregroundStyle(.green)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(deal.title)
                                .font(.title)
                                .fontWeight(.bold)

                            HStack(spacing: 12) {
                                if let stage = deal.stage {
                                    Text(stage.name)
                                        .font(.subheadline)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 4)
                                        .background(Color(hex: stage.color).opacity(0.2), in: Capsule())
                                }

                                if let company = deal.company {
                                    Text(company.name)
                                        .font(.subheadline)
                                        .foregroundStyle(.blue)
                                }
                            }
                        }

                        Spacer()

                        VStack(alignment: .trailing) {
                            Text(deal.formattedValue)
                                .font(.title2.monospacedDigit().bold())

                            if let probability = deal.probability {
                                Text("\(probability)% probability")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .padding(.bottom, 8)

                    // Deal Info
                    GroupBox("Deal Information") {
                        VStack(alignment: .leading, spacing: 12) {
                            if let closeDate = deal.expectedCloseDate {
                                InfoRow(icon: "calendar", label: "Expected Close", value: closeDate.formatted(date: .long, time: .omitted))
                            }
                            if let closedDate = deal.closedDate {
                                InfoRow(icon: "checkmark.circle", label: "Closed Date", value: closedDate.formatted(date: .long, time: .omitted))
                            }
                            if let isWon = deal.isWon {
                                InfoRow(icon: isWon ? "hand.thumbsup.fill" : "hand.thumbsdown.fill",
                                       label: "Outcome",
                                       value: isWon ? "Won" : "Lost")
                            }
                            InfoRow(icon: "clock", label: "Created", value: deal.createdAt.formatted(date: .long, time: .shortened))
                        }
                        .padding(.vertical, 4)
                    }

                    // Contacts
                    if !deal.contacts.isEmpty {
                        GroupBox("Contacts (\(deal.contacts.count))") {
                            VStack(alignment: .leading, spacing: 8) {
                                ForEach(deal.contacts) { contact in
                                    HStack(spacing: 10) {
                                        InitialsAvatar(initials: contact.initials, size: 28)
                                        VStack(alignment: .leading) {
                                            Text(contact.fullName)
                                            if let title = contact.jobTitle {
                                                Text(title)
                                                    .font(.caption)
                                                    .foregroundStyle(.secondary)
                                            }
                                        }
                                        Spacer()
                                    }
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }

                    // Tasks
                    if !deal.tasks.isEmpty {
                        GroupBox("Tasks (\(deal.tasks.count))") {
                            VStack(alignment: .leading, spacing: 8) {
                                ForEach(deal.tasks) { task in
                                    HStack {
                                        Button {
                                            task.toggleCompleted()
                                            try? context.save()
                                        } label: {
                                            Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                                                .foregroundStyle(task.isCompleted ? .green : .secondary)
                                        }
                                        .buttonStyle(.plain)

                                        Text(task.title)
                                            .strikethrough(task.isCompleted)
                                        Spacer()
                                    }
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }

                    // Activity
                    if !deal.activities.isEmpty {
                        GroupBox("Activity") {
                            ActivityTimelineView(activities: deal.activities.sorted { $0.occurredAt > $1.occurredAt })
                        }
                    }

                    // Notes
                    if let notes = deal.dealNotes, !notes.isEmpty {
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
            ContentUnavailableView("Deal Not Found", systemImage: "dollarsign.circle.badge.questionmark")
        }
    }
}
