import Foundation
import SwiftUI

@MainActor
class FeedViewModel: ObservableObject {
    @Published var feedItems: [FeedItem] = []
    @Published var events: [DetectionEvent] = []
    @Published var isLoading = false
    @Published var isLoadingMore = false
    @Published var errorMessage: String?
    @Published var hasMore = true
    
    internal let serverRepository: ServerRepository
    private let pageLimit = 50  // Увеличиваем лимит, чтобы получить больше событий
    private var nextOffset = 0
    private var seenEventKeys: Set<String> = []
    private var nameBySource: [String: String] = [:]
    
    init(serverRepository: ServerRepository) {
        self.serverRepository = serverRepository
    }
    
    func loadEvents() async {
        guard !isLoading else { return }
        
        // Если события уже загружены, не загружаем снова
        if !feedItems.isEmpty {
            print("📱 События уже загружены, пропускаем повторную загрузку")
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            // Сбрасываем состояние для новой загрузки
            nextOffset = 0
            seenEventKeys = []
            events = []
            feedItems = []

            // Загружаем имена камер, если еще не загружены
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
                }
            }

            // Загружаем события с большим лимитом, чтобы получить достаточно
            var allEvents: [DetectionEvent] = []
            var currentOffset = 0
            var hasMorePages = true
            
            // Загружаем страницы, пока не получим достаточно событий или не закончатся
            while allEvents.count < 10 && hasMorePages {
                let page = try await serverRepository.fetchLatestDetections(limit: pageLimit, offset: currentOffset, type: nil, join: true)
                
                if page.events.isEmpty {
                    hasMorePages = false
                } else {
                    allEvents.append(contentsOf: page.events)
                    currentOffset += page.events.count
                    print("📱 Загружена страница: \(page.events.count) событий, всего: \(allEvents.count)")
                }
                
                // Защита от бесконечного цикла
                if currentOffset > 1000 {
                    print("⚠️ Достигнут максимальный offset, останавливаем загрузку")
                    break
                }
            }
            
            // Обновляем состояние
            nextOffset = currentOffset
            hasMore = hasMorePages && allEvents.count >= 10
            events = allEvents
            self.feedItems = await mapEventsToFeedItems(allEvents)
            
            print("📱 Итого загружено \(allEvents.count) событий, hasMore: \(hasMore)")
            
        } catch {
            errorMessage = error.localizedDescription
            events = []
            feedItems = []
            print("❌ Ошибка при загрузке событий: \(error)")
        }
        
        isLoading = false
    }
    
    func loadMore() async {
        guard hasMore, !isLoadingMore else { return }
        isLoadingMore = true
        defer { isLoadingMore = false }
        
        do {
            // Загружаем события с большим лимитом, чтобы получить достаточно
            var newEvents: [DetectionEvent] = []
            var currentOffset = nextOffset
            var hasMorePages = true
            
            // Загружаем страницы, пока не получим достаточно событий или не закончатся
            while newEvents.count < 10 && hasMorePages {
                let page = try await serverRepository.fetchLatestDetections(limit: pageLimit, offset: currentOffset, type: nil, join: true)
                
                if page.events.isEmpty {
                    hasMorePages = false
                } else {
                    newEvents.append(contentsOf: page.events)
                    currentOffset += page.events.count
                    print("📱 Загружена страница для loadMore: \(page.events.count) событий, новых: \(newEvents.count)")
                }
                
                if currentOffset > 1000 {
                    break
                }
            }
            
            nextOffset = currentOffset
            hasMore = hasMorePages && newEvents.count >= 10
            
            events.append(contentsOf: newEvents)
            
            let newFeedItems = await mapEventsToFeedItems(newEvents)
            feedItems.append(contentsOf: newFeedItems)
            
            print("📱 LoadMore: добавлено \(newEvents.count) новых событий, всего: \(feedItems.count), hasMore: \(hasMore)")
            
        } catch {
            errorMessage = "Не удалось загрузить дополнительные события"
        }
    }
    
    // MARK: - Helper Methods
    
    func shouldShowLoadMoreButton() -> Bool {
        return hasMore && !isLoading && !isLoadingMore && feedItems.count >= 10
    }
    
    func canLoadMore() -> Bool {
        return hasMore && !isLoadingMore
    }
    
    private func mapEventsToFeedItems(_ eventsPage: [DetectionEvent]) async -> [FeedItem] {
        let repository = self.serverRepository
        let names = self.nameBySource
        let items = await withTaskGroup(of: FeedItem?.self, returning: [FeedItem].self) { group in
            for ev in eventsPage {
                group.addTask { [self] in
                    let fullSource = ev.source ?? ""
                    let vsKey = fullSource.replacingOccurrences(of: "hosts/", with: "")
                    let camName = names[vsKey] ?? names[fullSource] ?? vsKey
                    let title = camName
                    var thumb: Data? = nil
                    var thumbTimestamp: Date? = nil
                    if let source = ev.source {
                        let stripped = source.replacingOccurrences(of: "hosts/", with: "")
                        if let data1 = await fetchBestThumbnail(repository: repository, videosourceId: stripped, around: ev.timestamp) {
                            thumb = data1
                            thumbTimestamp = ev.timestamp
                        } else if let data2 = await fetchLatestCameraFrame(repository: repository, videosourceId: stripped) {
                            thumb = data2
                            thumbTimestamp = Date()
                        } else if let data3 = await fetchBestThumbnail(repository: repository, videosourceId: source, around: ev.timestamp) {
                            thumb = data3
                            thumbTimestamp = ev.timestamp
                        } else if let data4 = await fetchLatestCameraFrame(repository: repository, videosourceId: source) {
                            thumb = data4
                            thumbTimestamp = Date()
                        }
                    }
                    
                    guard let finalThumb = thumb else { return nil }

                    let id = ev.id ?? (vsKey + "|" + ISO8601DateFormatter().string(from: ev.timestamp))
                    let thumbnailURL = ev.source != nil ? await self.serverRepository.createImageURL(videosourceId: ev.source!.replacingOccurrences(of: "hosts/", with: ""), timestamp: ev.timestamp, width: 160, height: 90) : nil
                    
                    let feedItem = FeedItem(id: id, title: title, eventType: ev.type, timestamp: ev.timestamp, thumbnail: finalThumb, thumbnailURL: thumbnailURL, source: ev.source, origin: ev.origin, thumbnailTimestamp: thumbTimestamp)
                    
                    return feedItem
                }
            }
            var items: [FeedItem] = []
            for await item in group { if let i = item { items.append(i) } }
            return items.compactMap { $0 }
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

extension FeedViewModel {
    private func fetchBestThumbnail(repository: ServerRepository, videosourceId: String, around date: Date) async -> Data? {
        let end = date.addingTimeInterval(15)
        let start = date.addingTimeInterval(-15)
        if let frames = try? await repository.fetchFrameTimestamps(videosourceId: videosourceId, start: start, end: end, limit: 1), let ts = frames.timestamps.first {
            if let data = try? await repository.fetchFrame(
                videosourceId: videosourceId,
                startTime: ts,
                thresholdMillis: 1000,
                width: 1920,
                height: 1080,
                left: nil,
                top: nil,
                right: nil,
                bottom: nil,
                archive: nil
            ) {
                return data
            }
        }
        
        let timeOffsets = [0, 2, -2]
        for offset in timeOffsets {
            if let data = try? await repository.fetchFrame(
                videosourceId: videosourceId,
                startTime: date.addingTimeInterval(TimeInterval(offset)),
                thresholdMillis: 1500,
                width: 1920,
                height: 1080,
                left: nil,
                top: nil,
                right: nil,
                bottom: nil,
                archive: nil
            ) {
                return data
            }
        }
        
        return nil
    }

    private func fetchLatestCameraFrame(repository: ServerRepository, videosourceId: String) async -> Data? {
        if let frames = try? await repository.fetchLatestFrameTimestamps(videosourceId: videosourceId, limit: 1), let ts = frames.timestamps.first {
            if let data = try? await repository.fetchFrame(
                videosourceId: videosourceId,
                startTime: ts,
                thresholdMillis: 1000,
                width: 1920,
                height: 1080,
                left: nil,
                top: nil,
                right: nil,
                bottom: nil,
                archive: nil
            ) { return data }
        }
        return nil
    }
}
