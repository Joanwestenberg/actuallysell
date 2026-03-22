import SwiftUI
import SwiftData
import ActuallySellData

@Observable
@MainActor
final class NotesViewModel {
    func deleteNote(_ note: Note, context: ModelContext) {
        context.delete(note)
        try? context.save()
    }
}
