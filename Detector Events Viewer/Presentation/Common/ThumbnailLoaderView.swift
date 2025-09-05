struct ThumbnailLoaderView: View {
    let videoSourceId: String
    let timestamp: Date
    let repository: ServerRepository
    
    @State private var image: Image?
    @State private var isLoading = true
    @State private var loadError: Error?
    
    var body: some View {
        Group {
            if let image = image {
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 100, height: 100)
                    .clipped()
                    .cornerRadius(8)
            } else if !isLoading, loadError != nil {
                Rectangle()
                    .fill(Color.gray.opacity(0.12))
                    .frame(width: 100, height: 100)
                    .cornerRadius(8)
                    .overlay(
                        Image(systemName: "photo")
                            .font(.system(size: 24))
                            .foregroundColor(.gray)
                    )
                    .onAppear {
                        print("Thumbnail load failed for \(videoSourceId) at \(timestamp): \(loadError!.localizedDescription)")
                    }
            } else {
                ProgressView()
                    .frame(width: 100, height: 100)
                    .background(Color.gray.opacity(0.12))
                    .cornerRadius(8)
            }
        }
        .task {
            do {
                isLoading = true
                let data = try await repository.fetchFrame(videosourceId: videoSourceId, startTime: timestamp, width: 160, height: 90)
                if let uiImage = UIImage(data: data) {
                    image = Image(uiImage: uiImage)
                } else {
                    throw URLError(.cannotDecodeContentData)
                }
            } catch {
                loadError = error
                print("Thumbnail load error for \(videoSourceId) at \(timestamp): \(error.localizedDescription)")
            }
            isLoading = false
        }
    }
}