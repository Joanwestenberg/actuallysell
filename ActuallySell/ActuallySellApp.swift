import SwiftUI
import SwiftData
import ActuallySellData

@main
struct ActuallySellApp: App {
    let container: ModelContainer

    init() {
        do {
            container = try DataStore.makeContainer()
        } catch {
            fatalError("Failed to initialize data store: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(container)
        .commands {
            AppCommands()
        }
        .defaultSize(width: 1200, height: 800)

        Settings {
            SettingsView()
        }
    }
}
