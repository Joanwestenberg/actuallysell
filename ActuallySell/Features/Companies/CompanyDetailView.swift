import SwiftUI
import SwiftData
import ActuallySellData

struct CompanyDetailView: View {
    let companyID: UUID
    @Environment(\.modelContext) private var context
    @Query private var companies: [Company]

    private var company: Company? {
        companies.first { $0.id == companyID }
    }

    var body: some View {
        if let company {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    HStack(spacing: 16) {
                        Image(systemName: "building.2.fill")
                            .font(.system(size: 40))
                            .foregroundStyle(.blue)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(company.name)
                                .font(.title)
                                .fontWeight(.bold)

                            if let industry = company.industry {
                                Text(industry)
                                    .font(.title3)
                                    .foregroundStyle(.secondary)
                            }
                        }

                        Spacer()
                    }
                    .padding(.bottom, 8)

                    // Company Info
                    GroupBox("Company Information") {
                        VStack(alignment: .leading, spacing: 12) {
                            if let domain = company.domain {
                                InfoRow(icon: "globe", label: "Website", value: domain)
                            }
                            if let phone = company.phone {
                                InfoRow(icon: "phone", label: "Phone", value: phone)
                            }
                            if let address = company.address {
                                InfoRow(icon: "mappin", label: "Address", value: address)
                            }
                        }
                        .padding(.vertical, 4)
                    }

                    // Contacts
                    if !company.contacts.isEmpty {
                        GroupBox("Contacts (\(company.contacts.count))") {
                            VStack(alignment: .leading, spacing: 8) {
                                ForEach(company.contacts) { contact in
                                    HStack(spacing: 10) {
                                        InitialsAvatar(initials: contact.initials, size: 28)
                                        VStack(alignment: .leading) {
                                            Text(contact.fullName)
                                                .font(.body)
                                            if let title = contact.jobTitle {
                                                Text(title)
                                                    .font(.caption)
                                                    .foregroundStyle(.secondary)
                                            }
                                        }
                                        Spacer()
                                        if let email = contact.email {
                                            Text(email)
                                                .font(.caption)
                                                .foregroundStyle(.tertiary)
                                        }
                                    }
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }

                    // Deals
                    if !company.deals.isEmpty {
                        GroupBox("Deals (\(company.deals.count))") {
                            VStack(alignment: .leading, spacing: 8) {
                                ForEach(company.deals) { deal in
                                    HStack {
                                        Image(systemName: "dollarsign.circle.fill")
                                            .foregroundStyle(.green)
                                        Text(deal.title)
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

                    // Activity
                    if !company.activities.isEmpty {
                        GroupBox("Activity") {
                            ActivityTimelineView(activities: company.activities.sorted { $0.occurredAt > $1.occurredAt })
                        }
                    }

                    Spacer()
                }
                .padding(24)
            }
        } else {
            ContentUnavailableView("Company Not Found", systemImage: "building.2.badge.questionmark")
        }
    }
}
