import SwiftUI

public struct CardEvent: View {
    let feedItem: FeedItem
    public let repository: ServerRepository
    
    init(feedItem: FeedItem, repository: ServerRepository) {
        self.feedItem = feedItem
        self.repository = repository
    }
    
    public var body: some View {
        HStack(spacing: 12) {
            thumbnailView
            
            VStack(alignment: .leading, spacing: 6) {
                Text(feedItem.title)
                    .font(.system(size: 18, weight: .semibold))
                    .lineLimit(2)
                    .foregroundColor(.primary)
                if let t = feedItem.eventType {
                    Text(t)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Text(Self.dateTimeFormatter.string(from: feedItem.timestamp))
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            Image(systemName: "chevron.right")
                .font(.system(size: 20))
                .foregroundColor(.gray)
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .background(Color(.systemBackground))
    }
    
    private var thumbnailView: some View {
        Group {
            if let videoSourceId = feedItem.source {
                ThumbnailLoaderView(videoSourceId: videoSourceId, timestamp: feedItem.timestamp, repository: repository)
            } else {
                Rectangle()
                    .fill(Color.gray.opacity(0.12))
                    .frame(width: 100, height: 100)
                    .cornerRadius(8)
                    .overlay(
                        Image(systemName: "photo")
                            .font(.system(size: 24))
                            .foregroundColor(.gray)
                    )
            }
        }
    }
}

extension CardEvent {
    private static let dateTimeFormatter: DateFormatter = {
        let df = DateFormatter()
        df.locale = Locale.current
        df.dateFormat = "dd.MM.yyyy HH:mm:ss"
        return df
    }()
}
