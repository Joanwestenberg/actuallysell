import SwiftUI
import SwiftData
import ActuallySellData

struct ContactFormView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Company.name) private var companies: [Company]

    var existingContact: Contact?

    @State private var firstName = ""
    @State private var lastName = ""
    @State private var email = ""
    @State private var phone = ""
    @State private var jobTitle = ""
    @State private var address = ""
    @State private var notes = ""
    @State private var selectedCompany: Company?

    private var isEditing: Bool { existingContact != nil }
    private var isValid: Bool { !firstName.isEmpty && !lastName.isEmpty }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text(isEditing ? "Edit Contact" : "New Contact")
                    .font(.headline)
                Spacer()
                Button("Cancel") { dismiss() }
                    .keyboardShortcut(.cancelAction)
            }
            .padding()

            Divider()

            Form {
                Section("Name") {
                    TextField("First Name", text: $firstName)
                    TextField("Last Name", text: $lastName)
                }

                Section("Contact Info") {
                    TextField("Email", text: $email)
                    TextField("Phone", text: $phone)
                }

                Section("Work") {
                    TextField("Job Title", text: $jobTitle)
                    Picker("Company", selection: $selectedCompany) {
                        Text("None").tag(nil as Company?)
                        ForEach(companies) { company in
                            Text(company.name).tag(company as Company?)
                        }
                    }
                }

                Section("Additional") {
                    TextField("Address", text: $address)
                    TextField("Notes", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .formStyle(.grouped)

            Divider()

            // Footer
            HStack {
                Spacer()
                Button("Save") { save() }
                    .keyboardShortcut(.defaultAction)
                    .disabled(!isValid)
            }
            .padding()
        }
        .frame(width: 450, height: 550)
        .onAppear { loadExisting() }
    }

    private func loadExisting() {
        guard let contact = existingContact else { return }
        firstName = contact.firstName
        lastName = contact.lastName
        email = contact.email ?? ""
        phone = contact.phone ?? ""
        jobTitle = contact.jobTitle ?? ""
        address = contact.address ?? ""
        notes = contact.contactNotes ?? ""
        selectedCompany = contact.company
    }

    private func save() {
        if let contact = existingContact {
            contact.firstName = firstName
            contact.lastName = lastName
            contact.email = email.isEmpty ? nil : email
            contact.phone = phone.isEmpty ? nil : phone
            contact.jobTitle = jobTitle.isEmpty ? nil : jobTitle
            contact.address = address.isEmpty ? nil : address
            contact.contactNotes = notes.isEmpty ? nil : notes
            contact.company = selectedCompany
            contact.updatedAt = .now
        } else {
            let contact = Contact(
                firstName: firstName,
                lastName: lastName,
                email: email.isEmpty ? nil : email,
                phone: phone.isEmpty ? nil : phone,
                jobTitle: jobTitle.isEmpty ? nil : jobTitle,
                address: address.isEmpty ? nil : address,
                contactNotes: notes.isEmpty ? nil : notes,
                company: selectedCompany
            )
            context.insert(contact)

            let activity = Activity(type: .created, summary: "Contact created", contact: contact, company: selectedCompany)
            context.insert(activity)
        }

        try? context.save()
        dismiss()
    }
}
