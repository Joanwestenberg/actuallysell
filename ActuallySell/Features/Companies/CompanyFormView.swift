import SwiftUI
import SwiftData
import ActuallySellData

struct CompanyFormView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    var existingCompany: Company?

    @State private var name = ""
    @State private var domain = ""
    @State private var phone = ""
    @State private var address = ""
    @State private var industry = ""
    @State private var notes = ""

    private var isEditing: Bool { existingCompany != nil }
    private var isValid: Bool { !name.isEmpty }

    private let industries = [
        "Technology", "Finance", "Healthcare", "Education", "Media",
        "Retail", "Manufacturing", "Consulting", "Real Estate", "Software",
        "Marketing", "Legal", "Energy", "Transportation", "Other"
    ]

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(isEditing ? "Edit Company" : "New Company")
                    .font(.headline)
                Spacer()
                Button("Cancel") { dismiss() }
                    .keyboardShortcut(.cancelAction)
            }
            .padding()

            Divider()

            Form {
                Section("Company") {
                    TextField("Company Name", text: $name)
                    Picker("Industry", selection: $industry) {
                        Text("Select...").tag("")
                        ForEach(industries, id: \.self) { ind in
                            Text(ind).tag(ind)
                        }
                    }
                }

                Section("Contact Info") {
                    TextField("Website / Domain", text: $domain)
                    TextField("Phone", text: $phone)
                    TextField("Address", text: $address)
                }

                Section("Additional") {
                    TextField("Notes", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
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
        .frame(width: 450, height: 450)
        .onAppear { loadExisting() }
    }

    private func loadExisting() {
        guard let company = existingCompany else { return }
        name = company.name
        domain = company.domain ?? ""
        phone = company.phone ?? ""
        address = company.address ?? ""
        industry = company.industry ?? ""
        notes = company.notes ?? ""
    }

    private func save() {
        if let company = existingCompany {
            company.name = name
            company.domain = domain.isEmpty ? nil : domain
            company.phone = phone.isEmpty ? nil : phone
            company.address = address.isEmpty ? nil : address
            company.industry = industry.isEmpty ? nil : industry
            company.notes = notes.isEmpty ? nil : notes
            company.updatedAt = .now
        } else {
            let company = Company(
                name: name,
                domain: domain.isEmpty ? nil : domain,
                phone: phone.isEmpty ? nil : phone,
                address: address.isEmpty ? nil : address,
                industry: industry.isEmpty ? nil : industry,
                notes: notes.isEmpty ? nil : notes
            )
            context.insert(company)
        }

        try? context.save()
        dismiss()
    }
}
