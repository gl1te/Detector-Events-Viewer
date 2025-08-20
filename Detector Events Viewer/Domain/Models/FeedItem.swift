import Foundation

struct FeedItem: Identifiable {
    let id: String
    let title: String
    let eventType: String?
    let timestamp: Date
    let thumbnail: Data?
    let thumbnailURL: String?
    let source: String?
    let origin: String?
    let thumbnailTimestamp: Date?
}
