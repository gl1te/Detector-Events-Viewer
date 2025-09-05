import Foundation
import SwiftUI

@MainActor
class FeedViewModel: ObservableObject {
    @Published var feedItems: [FeedItem] = []
    @Published var isLoading = false
    @Published var isLoadingMore = false
    @Published var errorMessage: String?
    @Published var hasLoaded = false
    @Published var hasMore = true
    
    internal let serverRepository: ServerRepository
    private let pageLimit = 50
    private var nextOffset = 0
    private var seenEventKeys: Set<String> = []
    private var nameBySource: [String: String] = [:]
    
    init(serverRepository: ServerRepository) {
        self.serverRepository = serverRepository
    }
    
    func loadEvents() async {
        guard !isLoading else {
            return
        }
        
        await MainActor.run {
            isLoading = true
            errorMessage = nil
            feedItems = []
            nextOffset = 0
            seenEventKeys = []
            hasLoaded = false
            hasMore = true
        }
        
        do {
            if nameBySource.isEmpty {
                if let cameras = try? await serverRepository.fetchCameras(filter: nil, limit: 200) {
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
                    }
                    self.nameBySource = names
                } else {
                    print("loadEvents: Не удалось загрузить имена камер")
                }
            }
            
            let page = try await serverRepository.fetchLatestDetections(limit: pageLimit, offset: nextOffset, type: nil, join: true)
            let newItems = mapEventsToFeedItems(page.events)
            await MainActor.run {
                feedItems = newItems
                nextOffset += page.events.count
                hasMore = page.events.count > 0
                isLoading = false
                hasLoaded = true
            }
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
                feedItems = []
                isLoading = false
                hasLoaded = true
                print("loadEvents: Ошибка: \(error)")
            }
        }
    }
    
    func loadMore() async {
        guard hasMore, !isLoadingMore else {
            print("loadMore: Пропуск, hasMore=\(hasMore), isLoadingMore=\(isLoadingMore)")
            return
        }
        
        await MainActor.run {
            isLoadingMore = true
        }
        
        do {
            let page = try await serverRepository.fetchLatestDetections(limit: pageLimit, offset: nextOffset, type: nil, join: true)
            let newItems = mapEventsToFeedItems(page.events)
            await MainActor.run {
                feedItems.append(contentsOf: newItems)
                nextOffset += page.events.count
                hasMore = page.events.count > 0
                isLoadingMore = false
            }
        } catch {
            await MainActor.run {
                errorMessage = "Не удалось загрузить дополнительные события: \(error.localizedDescription)"
                isLoadingMore = false
                print("❌ loadMore: Ошибка: \(error)")
            }
        }
    }
    
    func shouldShowLoadMoreButton() -> Bool {
        return hasMore && !isLoading && !isLoadingMore && feedItems.count >= 10
    }
    
    private func mapEventsToFeedItems(_ eventsPage: [DetectionEvent]) -> [FeedItem] {
        var items: [FeedItem] = []
        for ev in eventsPage {
            let fullSource = ev.source ?? ""
            let vsKey = fullSource.replacingOccurrences(of: "hosts/", with: "")
            let camName = nameBySource[vsKey] ?? nameBySource[fullSource] ?? vsKey
            let title = camName
            let id = ev.id ?? (vsKey + "|" + ISO8601DateFormatter().string(from: ev.timestamp))
            let thumbnailURL = ev.source != nil ? serverRepository.createImageURL(videosourceId: vsKey, timestamp: ev.timestamp, width: 160, height: 90) : nil
            
            let feedItem = FeedItem(id: id, title: title, eventType: ev.type, timestamp: ev.timestamp, thumbnail: nil, thumbnailURL: thumbnailURL, source: ev.source, origin: ev.origin, thumbnailTimestamp: nil)
            items.append(feedItem)
        }
        
        var uniqueItems: [FeedItem] = []
        var duplicates = 0
        for item in items {
            let key = (item.source ?? "") + "|" + ISO8601DateFormatter().string(from: item.timestamp)
            if seenEventKeys.insert(key).inserted {
                uniqueItems.append(item)
            } else {
                duplicates += 1
            }
        }
        return uniqueItems
    }
}
