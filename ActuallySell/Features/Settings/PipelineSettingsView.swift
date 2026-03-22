import SwiftUI
import SwiftData
import ActuallySellData

struct PipelineSettingsView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Pipeline.sortOrder) private var pipelines: [Pipeline]
    @State private var newStageName = ""
    @State private var newStageColor = "#6366F1"

    private var defaultPipeline: Pipeline? {
        pipelines.first { $0.isDefault }
    }

    var body: some View {
        Form {
            if let pipeline = defaultPipeline {
                Section("Pipeline Stages") {
                    ForEach(pipeline.sortedStages) { stage in
                        HStack {
                            Circle()
                                .fill(Color(hex: stage.color))
                                .frame(width: 12, height: 12)

                            Text(stage.name)
                                .font(.body)

                            Spacer()

                            if stage.isClosedWon {
                                Text("Won")
                                    .font(.caption)
                                    .foregroundStyle(.green)
                            } else if stage.isClosedLost {
                                Text("Lost")
                                    .font(.caption)
                                    .foregroundStyle(.red)
                            }

                            Text("\(stage.dealCount) deals")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Section("Add Stage") {
                    HStack {
                        TextField("Stage Name", text: $newStageName)
                        Button("Add") {
                            addStage(to: pipeline)
                        }
                        .disabled(newStageName.isEmpty)
                    }
                }
            } else {
                ContentUnavailableView("No Pipeline", systemImage: "rectangle.split.3x1", description: Text("No default pipeline found."))
            }
        }
        .formStyle(.grouped)
        .padding()
    }

    private func addStage(to pipeline: Pipeline) {
        let maxOrder = pipeline.stages.map(\.sortOrder).max() ?? -1
        let stage = DealStage(
            name: newStageName,
            sortOrder: maxOrder + 1,
            color: newStageColor,
            pipeline: pipeline
        )
        context.insert(stage)
        try? context.save()
        newStageName = ""
    }
}
