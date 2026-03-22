import SwiftUI
import SwiftData
import ActuallySellData

struct NoteDetailView: View {
    let noteID: UUID
    @Environment(\.modelContext) private var context
    @Query private var notes: [Note]

    private var note: Note? {
        notes.first { $0.id == noteID }
    }

    var body: some View {
        if let note {
            NoteEditorView(note: note)
        } else {
            ContentUnavailableView("Note Not Found", systemImage: "note.text.badge.plus")
        }
    }
}

struct NoteEditorView: View {
    @Bindable var note: Note
    @Environment(\.modelContext) private var context

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Title
            TextField("Note Title", text: Binding(
                get: { note.title },
                set: { newValue in
                    note.title = newValue
                    note.updatedAt = .now
                }
            ))
            .font(.title2.bold())
            .textFieldStyle(.plain)
            .padding(.horizontal, 24)
            .padding(.top, 24)
            .padding(.bottom, 8)

            // Linked Items
            HStack(spacing: 12) {
                if let contact = note.contact {
                    Label(contact.fullName, systemImage: "person")
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.quaternary, in: Capsule())
                }
                if let company = note.company {
                    Label(company.name, systemImage: "building.2")
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.quaternary, in: Capsule())
                }
                if let deal = note.deal {
                    Label(deal.title, systemImage: "dollarsign.circle")
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.quaternary, in: Capsule())
                }

                Spacer()

                Text("Updated \(note.updatedAt, style: .relative) ago")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 12)

            Divider()

            // Body
            TextEditor(text: Binding(
                get: { note.body },
                set: { newValue in
                    note.body = newValue
                    note.updatedAt = .now
                }
            ))
            .font(.body)
            .padding(20)
            .scrollContentBackground(.hidden)
        }
        .onChange(of: note.body) {
            try? context.save()
        }
        .onChange(of: note.title) {
            try? context.save()
        }
    }
}

struct NoteFormView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Contact.lastName) private var contacts: [Contact]
    @Query(sort: \Company.name) private var companies: [Company]
    @Query(sort: \Deal.title) private var deals: [Deal]

    @State private var title = ""
    @State private var body = ""
    @State private var selectedContact: Contact?
    @State private var selectedCompany: Company?
    @State private var selectedDeal: Deal?

    var preselectedContact: Contact?
    var preselectedCompany: Company?
    var preselectedDeal: Deal?

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("New Note")
                    .font(.headline)
                Spacer()
                Button("Cancel") { dismiss() }
                    .keyboardShortcut(.cancelAction)
            }
            .padding()

            Divider()

            Form {
                Section("Note") {
                    TextField("Title", text: $title)
                    TextField("Content", text: $self.body, axis: .vertical)
                        .lineLimit(5...10)
                }

                Section("Link To") {
                    Picker("Contact", selection: $selectedContact) {
                        Text("None").tag(nil as Contact?)
                        ForEach(contacts) { c in
                            Text(c.fullName).tag(c as Contact?)
                        }
                    }
                    Picker("Company", selection: $selectedCompany) {
                        Text("None").tag(nil as Company?)
                        ForEach(companies) { c in
                            Text(c.name).tag(c as Company?)
                        }
                    }
                    Picker("Deal", selection: $selectedDeal) {
                        Text("None").tag(nil as Deal?)
                        ForEach(deals) { d in
                            Text(d.title).tag(d as Deal?)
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
                    .disabled(title.isEmpty && self.body.isEmpty)
            }
            .padding()
        }
        .frame(width: 480, height: 480)
        .onAppear {
            selectedContact = preselectedContact
            selectedCompany = preselectedCompany
            selectedDeal = preselectedDeal
        }
    }

    private func save() {
        let note = Note(
            title: title,
            body: self.body,
            contact: selectedContact,
            company: selectedCompany,
            deal: selectedDeal
        )
        context.insert(note)
        try? context.save()
        dismiss()
    }
}
