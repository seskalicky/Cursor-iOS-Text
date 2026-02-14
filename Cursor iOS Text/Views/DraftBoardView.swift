import SwiftUI

struct DraftBoardView: View {
    @State private var viewModel = DraftBoardViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                PositionFilterView(selectedPosition: $viewModel.selectedPosition)
                    .padding(.vertical, 8)
                    .onChange(of: viewModel.selectedPosition) {
                        viewModel.applyFilters()
                    }

                if viewModel.isLoading {
                    Spacer()
                    ProgressView("Loading players...")
                    Spacer()
                } else if let error = viewModel.errorMessage {
                    Spacer()
                    ContentUnavailableView {
                        Label("Failed to Load", systemImage: "exclamationmark.triangle")
                    } description: {
                        Text(error)
                    } actions: {
                        Button("Retry") {
                            Task { await viewModel.loadPlayers() }
                        }
                    }
                    Spacer()
                } else if viewModel.filteredPlayers.isEmpty {
                    Spacer()
                    ContentUnavailableView.search
                    Spacer()
                } else {
                    List {
                        ForEach(Array(viewModel.filteredPlayers.enumerated()), id: \.element.id) { index, player in
                            PlayerRowView(rank: index + 1, player: player)
                        }
                        .onMove { source, destination in
                            viewModel.movePlayer(from: source, to: destination)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Draft Board")
            .searchable(text: $viewModel.searchText, prompt: "Search players...")
            .onChange(of: viewModel.searchText) {
                viewModel.applyFilters()
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Reset") {
                        viewModel.resetRankings()
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    EditButton()
                }
            }
            .task {
                await viewModel.loadPlayers()
            }
        }
    }
}

#Preview {
    DraftBoardView()
}
