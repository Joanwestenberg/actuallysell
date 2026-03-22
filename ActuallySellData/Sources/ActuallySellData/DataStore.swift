import Foundation
import SwiftData

public struct DataStore {
    public static let schema = Schema([
        Contact.self,
        Company.self,
        Deal.self,
        DealStage.self,
        Pipeline.self,
        TaskItem.self,
        Note.self,
        Activity.self,
        Tag.self,
    ])

    public static func makeContainer(inMemory: Bool = false) throws -> ModelContainer {
        let config = ModelConfiguration(
            "ActuallySell",
            schema: schema,
            isStoredInMemoryOnly: inMemory,
            cloudKitDatabase: inMemory ? .none : .automatic
        )
        let container = try ModelContainer(for: schema, configurations: [config])
        seedDefaultPipelineIfNeeded(in: container)
        return container
    }

    @MainActor
    private static func seedDefaultPipelineIfNeeded(in container: ModelContainer) {
        let context = container.mainContext
        let descriptor = FetchDescriptor<Pipeline>()
        let count = (try? context.fetchCount(descriptor)) ?? 0

        guard count == 0 else { return }

        let pipeline = Pipeline(name: "Sales Pipeline", isDefault: true, sortOrder: 0)
        context.insert(pipeline)

        let stages: [(String, String, Bool, Bool)] = [
            ("Lead", "#94A3B8", false, false),
            ("Qualified", "#3B82F6", false, false),
            ("Proposal", "#8B5CF6", false, false),
            ("Negotiation", "#F59E0B", false, false),
            ("Closed Won", "#22C55E", true, false),
            ("Closed Lost", "#EF4444", false, true),
        ]

        for (index, (name, color, isWon, isLost)) in stages.enumerated() {
            let stage = DealStage(
                name: name,
                sortOrder: index,
                color: color,
                isClosedWon: isWon,
                isClosedLost: isLost,
                pipeline: pipeline
            )
            context.insert(stage)
        }

        try? context.save()
    }

    @MainActor
    public static func makePreviewContainer() -> ModelContainer {
        let container = try! makeContainer(inMemory: true)
        SampleData.populate(context: container.mainContext)
        return container
    }
}
