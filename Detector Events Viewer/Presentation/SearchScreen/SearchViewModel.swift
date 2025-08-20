import Foundation
import SwiftUI

enum SearchSort: Hashable {
    case byLatest
    case byName
}

@MainActor
final class SearchViewModel: ObservableObject {
    @Published var query: String = ""
    @Published var isLoading: Bool = false
    @Published var isLoadingMore: Bool = false
    @Published var errorMessage: String? = nil
    @Published var cameras: [CameraInfo] = []
    
    @Published var hasMore: Bool = false
    private let pageSize: Int = 20
    private var autoLoadsDone: Int = 0
    private let maxAutoLoads: Int = 2
    
    private var allCameras: [CameraInfo] = []
    private var cameraCursor: Int = 0
    private var orderedCameras: [CameraInfo] = []
    private var seenCameraKeys: Set<String> = []
    
    var showLoadMoreButton: Bool { hasMore && autoLoadsDone >= maxAutoLoads }
    var canAutoLoadMore: Bool { hasMore && autoLoadsDone < maxAutoLoads }
    
    let serverRepository: ServerRepository
    @Published var sortOption: SearchSort = .byLatest
    
    init(serverRepository: ServerRepository) {
        self.serverRepository = serverRepository
    }
    
    func bootstrap() async {
        await search()
    }
    
    func search() async {
        isLoading = true
        defer { isLoading = false }
        errorMessage = nil
        cameras = []
        autoLoadsDone = 0
        cameraCursor = 0
        seenCameraKeys = []
        do {
            let allCameras = try await serverRepository.fetchCameras(filter: nil, limit: 1000)
            let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            
            var unique: [CameraInfo] = []
            var seen: Set<String> = []
            for cam in allCameras {
                let key = cam.videoSourceId.replacingOccurrences(of: "hosts/", with: "").lowercased()
                if seen.insert(key).inserted { unique.append(cam) }
            }
            self.allCameras = unique.filter { cam in
                if q.isEmpty { return true }
                let dn = (cam.displayName ?? "").lowercased()
                let di = (cam.displayId ?? "").lowercased()
                let vs = cam.videoSourceId.replacingOccurrences(of: "hosts/", with: "").lowercased()
                return dn.contains(q) || di.contains(q) || vs.contains(q)
            }
            
            switch sortOption {
            case .byName:
                orderedCameras = self.allCameras.sorted { ($0.displayName ?? $0.displayId ?? $0.videoSourceId) < ($1.displayName ?? $1.displayId ?? $1.videoSourceId) }
            case .byLatest:
                orderedCameras = self.allCameras
            }
            hasMore = !self.allCameras.isEmpty
            await loadNextPage()
        } catch {
            errorMessage = error.localizedDescription
            self.allCameras = []
            orderedCameras = []
            hasMore = false
        }
    }
    
    func loadMore(auto: Bool) async {
        guard hasMore, !isLoadingMore else { return }
        if auto && autoLoadsDone >= maxAutoLoads { return }
        isLoadingMore = true
        defer {
            isLoadingMore = false
            if auto { autoLoadsDone += 1 }
        }
        await loadNextPage()
    }
    
    func manualLoadMore() async {
        await loadMore(auto: false)
    }
    
    private func loadNextPage() async {
        let startIndex = cameraCursor
        let currentCameras = orderedCameras
        guard startIndex < currentCameras.count else { hasMore = false; return }
        let endIndex = min(startIndex + pageSize, currentCameras.count)
        let pageCameras = Array(currentCameras[startIndex..<endIndex])
        
        for cam in pageCameras {
            let key = cam.videoSourceId.replacingOccurrences(of: "hosts/", with: "").lowercased()
            guard seenCameraKeys.insert(key).inserted else { continue }
            cameras.append(cam)
        }
        
        cameraCursor = min(endIndex, orderedCameras.count)
        hasMore = cameraCursor < orderedCameras.count
    }
}


