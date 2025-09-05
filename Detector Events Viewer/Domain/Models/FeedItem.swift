import Foundation

struct FeedItem: Identifiable, Equatable {
    let id: String
    let title: String
    let eventType: String?
    let timestamp: Date
    let thumbnail: Data? 
    let thumbnailURL: URL?
    let source: String?
    let origin: String?
    let thumbnailTimestamp: Date?
}
