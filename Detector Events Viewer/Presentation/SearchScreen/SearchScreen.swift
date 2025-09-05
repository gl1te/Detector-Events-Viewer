import SwiftUI

public struct SearchScreen: View {
    @StateObject var viewModel: SearchViewModel
    @State private var selectedCamera: CameraInfo?
    @State private var showingCameraEvents = false
    @State private var isLoadingCameraEvents = false
    
     init(viewModel: SearchViewModel) {
        self._viewModel = StateObject(wrappedValue: viewModel)
    }
    
    public var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                SearchBar(text: $viewModel.query)
                    .padding(.horizontal)
                    .padding(.top)
                
                if viewModel.isLoading {
                    Spacer()
                    ProgressView("Loading cameras...")
                        .font(.headline)
                    Spacer()
                } else if let errorMessage = viewModel.errorMessage {
                    Spacer()
                    VStack(spacing: 16) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.system(size: 48))
                            .foregroundColor(.orange)
                        Text("Error")
                            .font(.title2)
                            .fontWeight(.semibold)
                        Text(errorMessage)
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                    Spacer()
                } else if viewModel.cameras.isEmpty && !viewModel.query.isEmpty {
                    Spacer()
                    VStack(spacing: 16) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 48))
                            .foregroundColor(.gray)
                        Text("No cameras found")
                            .font(.title2)
                            .fontWeight(.semibold)
                        Text("Try adjusting your search terms")
                            .font(.body)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.cameras, id: \.videoSourceId) { camera in
                                CameraCard(camera: camera) {
                                    Task {
                                        await loadCameraEventsAndShow(camera: camera)
                                    }
                                }
                            }
                            
                            if viewModel.isLoadingMore {
                                HStack {
                                    ProgressView()
                                        .scaleEffect(0.8)
                                    Text("Loading more...")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .padding()
                            }
                            
                            if viewModel.showLoadMoreButton {
                                Button(action: {
                                    Task {
                                        await viewModel.manualLoadMore()
                                    }
                                }) {
                                    Text("Load More")
                                        .font(.headline)
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity)
                                        .padding()
                                        .background(Color.blue)
                                        .cornerRadius(10)
                                }
                                .padding(.horizontal)
                                .padding(.bottom)
                            }
                        }
                        .padding(.top)
                    }
                }
            }
            .onChange(of: viewModel.query) { _, newValue in
                Task {
                    await viewModel.search()
                }
            }
            .task {
                await viewModel.bootstrap()
            }
            .sheet(isPresented: $showingCameraEvents) {
                if let camera = selectedCamera {
                    CameraEventsScreen(camera: camera, repository: viewModel.serverRepository)
                        .onDisappear {
                            selectedCamera = nil
                        }
                }
            }
            .onChange(of: showingCameraEvents) { _, newValue in
                if !newValue {
                    selectedCamera = nil
                }
            }
        }
    }
    
    private func loadCameraEventsAndShow(camera: CameraInfo) async {
        await MainActor.run {
            selectedCamera = camera
            isLoadingCameraEvents = true
        }
        
        await MainActor.run {
            isLoadingCameraEvents = false
            showingCameraEvents = true
        }
    }
}

struct CameraCard: View {
    let camera: CameraInfo
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(camera.displayName ?? camera.displayId ?? "Unknown Camera")
                        .font(.headline)
                        .foregroundColor(.primary)
                        .lineLimit(2)
                    
                    Text(camera.videoSourceId.replacingOccurrences(of: "hosts/", with: ""))
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    if camera.hasDetectors {
                        HStack(spacing: 4) {
                            Image(systemName: "video.fill")
                                .font(.caption)
                                .foregroundColor(.green)
                            Text("Active")
                                .font(.caption)
                                .foregroundColor(.green)
                        }
                    } else {
                        HStack(spacing: 4) {
                            Image(systemName: "video.slash")
                                .font(.caption)
                                .foregroundColor(.red)
                            Text("Inactive")
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                    }
                    
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
        }
        .buttonStyle(PlainButtonStyle())
        .padding(.horizontal)
    }
}

struct CameraEventsScreen: View {
    let camera: CameraInfo
    let repository: ServerRepository
    @State private var items: [FeedItem] = []
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var hasLoaded = false
    @State private var hasMore = true
    @State private var isLoadingMore = false
    @State private var nextOffset = 0
    @State private var seenEventKeys: Set<String> = []
    @State private var nameBySource: [String: String] = [:]
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                if isLoading && !hasLoaded {
                    Spacer()
                    VStack(spacing: 16) {
                        ProgressView()
                            .scaleEffect(1.5)
                        Text("Loading events...")
                            .font(.headline)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                } else if let errorMessage = errorMessage {
                    Spacer()
                    VStack(spacing: 16) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.system(size: 48))
                            .foregroundColor(.orange)
                        Text("Error")
                            .font(.title2)
                            .fontWeight(.semibold)
                        Text(errorMessage)
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                        
                        Button("Retry") {
                            Task {
                                await loadCameraEvents()
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .padding(.top)
                    }
                    .padding()
                    Spacer()
                } else if items.isEmpty && hasLoaded {
                    Spacer()
                    VStack(spacing: 16) {
                        Image(systemName: "video.slash")
                            .font(.system(size: 48))
                            .foregroundColor(.gray)
                        Text("No events found")
                            .font(.title2)
                            .fontWeight(.semibold)
                        Text("This camera has no detection events")
                            .font(.body)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    Spacer()
                } else if !items.isEmpty {
                    ScrollView {
                        LazyVStack(spacing: 8) {
                            ForEach(items, id: \.id) { item in
                                eventRow(item: item)
                            }
                            
                            if isLoadingMore {
                                ProgressView()
                                    .frame(height: 60)
                            }
                            
                            if hasMore && !isLoadingMore && items.count >= 10 {
                                Button(action: {
                                    Task {
                                        await loadMore()
                                    }
                                }) {
                                    HStack {
                                        Image(systemName: "arrow.down.circle")
                                        Text("Load more")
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
                            
                            if !hasMore && !items.isEmpty {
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
            .navigationTitle("\(camera.displayName ?? camera.displayId ?? "Camera") (\(items.count))")
            .navigationBarTitleDisplayMode(.large)
            .navigationBarBackButtonHidden(false)
        }
        .task {
            if !hasLoaded {
                await loadCameraEvents()
            }
        }
    }
    
    private func eventRow(item: FeedItem) -> some View {
        NavigationLink(destination: DetailScreen(item: item, repository: repository)) {
            CardEvent(feedItem: item, repository: repository)
        }
        .onAppear {
            if item == items.last && hasMore && !isLoadingMore {
                Task { await loadMore() }
            }
        }
    }
    
    private func loadCameraEvents() async {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
            items = []
            nextOffset = 0
            seenEventKeys = []
        }
        
        do {    
            if nameBySource.isEmpty {
                let cameras = try await repository.fetchCameras(filter: nil, limit: 200)
                var names: [String: String] = [:]
                for cam in cameras {
                    let full = cam.videoSourceId
                    let stripped = full.replacingOccurrences(of: "hosts/", with: "")
                    let display = cam.displayName ?? cam.displayId ?? stripped
                    names[full] = display
                    names[stripped] = display
                    if let firstSlash = stripped.firstIndex(of: "/") {
                        let tail = String(stripped[stripped.index(after: firstSlash)...])
                        names[tail] = display
                    }
                    self.nameBySource = names
                }
            }
            
            let stripped = camera.videoSourceId.replacingOccurrences(of: "hosts/", with: "")
            let response = try await repository.fetchLatestDetectionsForCamera(videosourceId: stripped, limit: 50, offset: nil, join: true)
            
            hasMore = response.events.count >= 50
            nextOffset = response.events.count
            
            let built = mapEventsToFeedItems(response.events)
            await MainActor.run {
                items = built
                isLoading = false
                hasLoaded = true
            }
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
                items = []
                isLoading = false
                hasLoaded = true
            }
        }
    }
    
    private func loadMore() async {
        guard hasMore, !isLoadingMore else { return }
        isLoadingMore = true
        defer { isLoadingMore = false }
        
        do {
            let stripped = camera.videoSourceId.replacingOccurrences(of: "hosts/", with: "")
            let response = try await repository.fetchLatestDetectionsForCamera(videosourceId: stripped, limit: 50, offset: nextOffset, join: true)
            
            hasMore = response.events.count >= 50
            nextOffset += response.events.count
            
            let newItems = mapEventsToFeedItems(response.events)
            await MainActor.run {
                items.append(contentsOf: newItems)
                print("📱 CameraEvents: добавлено \(newItems.count) новых событий, всего: \(items.count)")
            }
        } catch {
            print("❌ Ошибка при загрузке дополнительных событий: \(error)")
        }
    }
    
    private func mapEventsToFeedItems(_ eventsPage: [DetectionEvent]) -> [FeedItem] {
        var items: [FeedItem] = []
        for ev in eventsPage {
            let fullSource = ev.source ?? ""
            let vsKey = fullSource.replacingOccurrences(of: "hosts/", with: "")
            let camName = nameBySource[vsKey] ?? nameBySource[fullSource] ?? vsKey
            let title = camName
            let id = ev.id ?? (vsKey + "|" + ISO8601DateFormatter().string(from: ev.timestamp))
            let thumbnailURL = ev.source != nil ? repository.createImageURL(videosourceId: vsKey, timestamp: ev.timestamp, width: 160, height: 90) : nil
            
            let feedItem = FeedItem(id: id, title: title, eventType: ev.type, timestamp: ev.timestamp, thumbnail: nil, thumbnailURL: thumbnailURL, source: ev.source, origin: ev.origin, thumbnailTimestamp: nil)
            items.append(feedItem)
        }
        
        var uniqueItems: [FeedItem] = []
        for item in items {
            let key = (item.source ?? "") + "|" + ISO8601DateFormatter().string(from: item.timestamp)
            if seenEventKeys.insert(key).inserted {
                uniqueItems.append(item)
            }
        }
        
        return uniqueItems
    }
}
