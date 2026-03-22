import SwiftUI

struct SettingsView: View {
    var body: some View {
        TabView {
            GeneralSettingsView()
                .tabItem {
                    Label("General", systemImage: "gear")
                }

            PipelineSettingsView()
                .tabItem {
                    Label("Pipeline", systemImage: "rectangle.split.3x1")
                }
        }
        .frame(width: 500, height: 400)
    }
}

struct GeneralSettingsView: View {
    @AppStorage("defaultCurrency") private var defaultCurrency = "USD"
    @AppStorage("showWelcome") private var showWelcome = true

    private let currencies = ["USD", "EUR", "GBP", "CAD", "AUD", "JPY"]

    var body: some View {
        Form {
            Section("Preferences") {
                Picker("Default Currency", selection: $defaultCurrency) {
                    ForEach(currencies, id: \.self) { currency in
                        Text(currency).tag(currency)
                    }
                }
            }

            Section("About") {
                LabeledContent("Version", value: "1.0.0")
                LabeledContent("App", value: "ActuallySell")
            }
        }
        .formStyle(.grouped)
        .padding()
    }
}
