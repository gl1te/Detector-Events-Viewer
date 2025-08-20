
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
            await viewModel.loadEvents()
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
                    ForEach(Array(viewModel.feedItems.enumerated()), id: \.element.id) { idx, item in
                        NavigationLink(destination: DetailScreen(item: item, repository: viewModel.serverRepository)) {
                            CardEvent(feedItem: item)
                        }
                            .onAppear {
                                if idx == viewModel.feedItems.count - 1 && viewModel.hasMore && !viewModel.isLoadingMore {
                                    print("🔄 Автоматическая загрузка при прокрутке: элемент \(idx + 1) из \(viewModel.feedItems.count)")
                                    let vm = viewModel
                                    Task { await vm.loadMore() }
                                }
                            }
                    }
                    if viewModel.isLoadingMore {
                        ProgressView()
                            .frame(height: 60)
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
                    
                    if !viewModel.hasMore && !viewModel.feedItems.isEmpty {
                        Text("Все события загружены")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding()
                    }
                }
                .padding(.vertical, 6)
            }
        }
    }
}

struct DetectionEventRow: View {
    let event: DetectionEvent
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(event.type)
                .font(.headline)
            Text(DateFormatter.localizedString(from: event.timestamp, dateStyle: .medium, timeStyle: .medium))
                .font(.subheadline)
                .foregroundColor(.secondary)
            if let source = event.source {
                Text(source)
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(8)
        .padding(.horizontal)
    }
}

// (sentinel removed; using onAppear of the last cell)
