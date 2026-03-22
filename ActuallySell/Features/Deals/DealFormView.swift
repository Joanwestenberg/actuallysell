import SwiftUI
import SwiftData
import ActuallySellData

struct DealFormView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Company.name) private var companies: [Company]
    @Query(filter: #Predicate<Pipeline> { $0.isDefault }) private var pipelines: [Pipeline]
    @Query(sort: \Contact.lastName) private var allContacts: [Contact]

    var existingDeal: Deal?

    @State private var title = ""
    @State private var valueString = ""
    @State private var probability = 50
    @State private var expectedCloseDate = Date.now.addingTimeInterval(30 * 24 * 60 * 60)
    @State private var hasCloseDate = true
    @State private var selectedCompany: Company?
    @State private var selectedStage: DealStage?
    @State private var notes = ""

    private var isEditing: Bool { existingDeal != nil }
    private var isValid: Bool { !title.isEmpty }

    private var pipeline: Pipeline? { pipelines.first }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(isEditing ? "Edit Deal" : "New Deal")
                    .font(.headline)
                Spacer()
                Button("Cancel") { dismiss() }
                    .keyboardShortcut(.cancelAction)
            }
            .padding()

            Divider()

            Form {
                Section("Deal") {
                    TextField("Deal Title", text: $title)

                    HStack {
                        Text("$")
                        TextField("Value", text: $valueString)
                    }

                    if let pipeline {
                        Picker("Stage", selection: $selectedStage) {
                            Text("Select...").tag(nil as DealStage?)
                            ForEach(pipeline.sortedStages) { stage in
                                HStack {
                                    Circle().fill(Color(hex: stage.color)).frame(width: 8, height: 8)
                                    Text(stage.name)
                                }
                                .tag(stage as DealStage?)
                            }
                        }
                    }

                    HStack {
                        Text("Probability")
                        Slider(value: .init(get: { Double(probability) },
                                           set: { probability = Int($0) }),
                               in: 0...100, step: 5)
                        Text("\(probability)%")
                            .monospacedDigit()
                            .frame(width: 40)
                    }
                }

                Section("Details") {
                    Picker("Company", selection: $selectedCompany) {
                        Text("None").tag(nil as Company?)
                        ForEach(companies) { company in
                            Text(company.name).tag(company as Company?)
                        }
                    }

                    Toggle("Expected Close Date", isOn: $hasCloseDate)
                    if hasCloseDate {
                        DatePicker("Close Date", selection: $expectedCloseDate, displayedComponents: .date)
                    }
                }

                Section("Notes") {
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
        .frame(width: 480, height: 580)
        .onAppear {
            loadExisting()
            if selectedStage == nil, let firstStage = pipeline?.sortedStages.first {
                selectedStage = firstStage
            }
        }
    }

    private func loadExisting() {
        guard let deal = existingDeal else { return }
        title = deal.title
        if let value = deal.value {
            valueString = "\(value)"
        }
        probability = deal.probability ?? 50
        if let closeDate = deal.expectedCloseDate {
            expectedCloseDate = closeDate
            hasCloseDate = true
        } else {
            hasCloseDate = false
        }
        selectedCompany = deal.company
        selectedStage = deal.stage
        notes = deal.dealNotes ?? ""
    }

    private func save() {
        let value = Decimal(string: valueString)

        if let deal = existingDeal {
            deal.title = title
            deal.value = value
            deal.probability = probability
            deal.expectedCloseDate = hasCloseDate ? expectedCloseDate : nil
            deal.company = selectedCompany
            deal.stage = selectedStage
            deal.pipeline = pipeline
            deal.dealNotes = notes.isEmpty ? nil : notes
            deal.updatedAt = .now
        } else {
            let deal = Deal(
                title: title,
                value: value,
                probability: probability,
                expectedCloseDate: hasCloseDate ? expectedCloseDate : nil,
                stage: selectedStage,
                pipeline: pipeline,
                company: selectedCompany
            )
            deal.dealNotes = notes.isEmpty ? nil : notes
            context.insert(deal)

            let activity = Activity(type: .created, summary: "Deal created", deal: deal, company: selectedCompany)
            context.insert(activity)
        }

        try? context.save()
        dismiss()
    }
}
