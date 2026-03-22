import SwiftUI
import SwiftData
import ActuallySellData

struct NoteListView: View {
    @Bindable var router: NavigationRouter
    @Environment(\.modelContext) private var context
    @Query(sort: \Note.updatedAt, order: .reverse) private var notes: [Note]
    @State private var viewModel = NotesViewModel()

    private var filteredNotes: [Note] {
        let searchText = router.searchText.lowercased()
        guard !searchText.isEmpty else { return notes }
        return notes.filter { note in
            note.title.lowercased().contains(searchText) ||
            note.body.lowercased().contains(searchText)
        }
    }

    var body: some View {
        List(selection: $router.selectedNoteID) {
            ForEach(filteredNotes) { note in
                NoteRow(note: note)
                    .tag(note.id)
            }
            .onDelete { offsets in
                for index in offsets {
                    viewModel.deleteNote(filteredNotes[index], context: context)
                }
            }
        }
        .navigationTitle("Notes")
        .overlay {
            if filteredNotes.isEmpty {
                ContentUnavailableView {
                    Label("No Notes", systemImage: "note.text")
                } description: {
                    Text("Create a note to capture important information.")
                } actions: {
                    Button("New Note") {
                        router.showingNewNote = true
                    }
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    router.showingNewNote = true
                } label: {
                    Label("New Note", systemImage: "plus")
                }
            }
        }
    }
}

struct NoteRow: View {
    let note: Note

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(note.title.isEmpty ? "Untitled Note" : note.title)
                    .font(.headline)
                Spacer()
                Text(note.updatedAt, style: .relative)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }

            Text(note.body.prefix(120))
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(2)

            HStack(spacing: 8) {
                if let contact = note.contact {
                    Label(contact.fullName, systemImage: "person")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
                if let company = note.company {
                    Label(company.name, systemImage: "building.2")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
                if let deal = note.deal {
                    Label(deal.title, systemImage: "dollarsign.circle")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }
        }
        .padding(.vertical, 4)
    }
}
