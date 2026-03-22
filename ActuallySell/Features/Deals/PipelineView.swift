import SwiftUI
import SwiftData
import ActuallySellData

struct PipelineView: View {
    @Bindable var router: NavigationRouter
    @Environment(\.modelContext) private var context
    @Query(filter: #Predicate<Pipeline> { $0.isDefault }) private var pipelines: [Pipeline]
    @State private var viewModel = DealsViewModel()

    private var pipeline: Pipeline? { pipelines.first }

    var body: some View {
        VStack(spacing: 0) {
            if let pipeline {
                switch viewModel.viewMode {
                case .board:
                    PipelineBoardView(pipeline: pipeline, router: router, viewModel: viewModel)
                case .list:
                    DealListView(pipeline: pipeline, router: router, viewModel: viewModel)
                }
            } else {
                ContentUnavailableView("No Pipeline", systemImage: "rectangle.split.3x1", description: Text("Create a pipeline to start tracking deals."))
            }
        }
        .navigationTitle("Deals")
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Picker("View", selection: $viewModel.viewMode) {
                    ForEach(DealsViewModel.ViewMode.allCases, id: \.self) { mode in
                        Label(mode.rawValue, systemImage: mode.icon).tag(mode)
                    }
                }
                .pickerStyle(.segmented)

                Button {
                    router.showingNewDeal = true
                } label: {
                    Label("Add Deal", systemImage: "plus")
                }
            }
        }
    }
}

struct PipelineBoardView: View {
    let pipeline: Pipeline
    @Bindable var router: NavigationRouter
    let viewModel: DealsViewModel
    @Environment(\.modelContext) private var context

    var body: some View {
        ScrollView(.horizontal, showsIndicators: true) {
            HStack(alignment: .top, spacing: 16) {
                ForEach(pipeline.sortedStages) { stage in
                    PipelineColumnView(
                        stage: stage,
                        router: router,
                        viewModel: viewModel
                    )
                }
            }
            .padding(16)
        }
        .background(Color(.windowBackgroundColor).opacity(0.5))
    }
}
