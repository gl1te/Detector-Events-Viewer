import SwiftUI

struct FeedScreen: View {
    @StateObject private var viewModel: FeedViewModel
    
    init(viewModel: FeedViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            content
        }
        .navigationTitle("Events (\(viewModel.feedItems.count))")
        .task(priority: .userInitiated) {
            if !viewModel.hasLoaded {
                await viewModel.loadEvents()
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.isLoading {
            Spacer()
            VStack(spacing: 16) {
                ProgressView()
                    .scaleEffect(1.5)
                Text("Loading events...")
                    .font(.headline)
                    .foregroundColor(.secondary)
            }
            Spacer()
        } else if let error = viewModel.errorMessage {
            Spacer()
            VStack(spacing: 16) {
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 48))
                    .foregroundColor(.red)
                Text("Error")
                    .font(.title2)
                    .fontWeight(.semibold)
                Text(error)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding()
            Spacer()
        } else if viewModel.feedItems.isEmpty {
            Spacer()
            VStack(spacing: 16) {
                Image(systemName: "tray")
                    .font(.system(size: 48))
                    .foregroundColor(.gray)
                Text("No events found")
                    .font(.title2)
                    .fontWeight(.semibold)
                Text("No detection events available")
                    .font(.body)
                    .foregroundColor(.secondary)
            }
            .padding()
            Spacer()
        } else {
            ScrollView {
                LazyVStack(spacing: 8) {
                    ForEach(viewModel.feedItems, id: \.id) { item in
                        NavigationLink(destination: DetailScreen(item: item, repository: viewModel.serverRepository)) {
                            CardEvent(feedItem: item, repository: viewModel.serverRepository)
                        }
                        .onAppear {
                            print("📱 onAppear: item=\(item.id), isLast=\(item == viewModel.feedItems.last), hasMore=\(viewModel.hasMore), isLoadingMore=\(viewModel.isLoadingMore)")
                            if item == viewModel.feedItems.last && viewModel.hasMore && !viewModel.isLoadingMore {
                                Task {
                                    await viewModel.loadMore()
                                }
                            }
                        }
                    }
                    if viewModel.isLoadingMore {
                        ProgressView()
                            .frame(height: 60)
                            .id(UUID())
                    }
                    
                    if viewModel.shouldShowLoadMoreButton() {
                        Button(action: {
                            Task {
                                await viewModel.loadMore()
                            }
                        }) {
                            HStack {
                                Image(systemName: "arrow.down.circle")
                                Text("Загрузить еще")
                            }
                            .font(.headline)
                            .foregroundColor(.blue)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(10)
                        }
                        .padding(.horizontal)
                        .padding(.top, 10)
                    }
                    
                   
                }
                .padding(.vertical, 6)
            }
        }
    }
}
