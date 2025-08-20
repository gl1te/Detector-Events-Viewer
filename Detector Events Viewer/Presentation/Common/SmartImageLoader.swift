import SwiftUI
import UIKit

struct SmartImageLoader: View {
    let url: String?
    let size: CGSize
    let placeholder: () -> AnyView
    
    @State private var image: UIImage?
    @State private var isLoading = false
    
    init(url: String?, size: CGSize = CGSize(width: 100, height: 100), @ViewBuilder placeholder: @escaping () -> AnyView) {
        self.url = url
        self.size = size
        self.placeholder = placeholder
    }
    
    var body: some View {
        Group {
            if let image = image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: size.width, height: size.height)
                    .clipped()
            } else {
                placeholder()
                    .frame(width: size.width, height: size.height)
            }
        }
        .onAppear {
            loadImage()
        }
    }
    
    private func loadImage() {
        guard let url = url, image == nil, !isLoading else { 
            print("🔄 SmartImageLoader: Skipping load - url: \(url ?? "nil"), image: \(image != nil), isLoading: \(isLoading)")
            return 
        }
        
        
        if let cachedImage = ImageCache.shared.getImage(forKey: url) {
            self.image = cachedImage
            return
        }
        
        print("🔄 SmartImageLoader: No cache, loading from network: \(url)")
        isLoading = true
        
        Task {
            do {
                let data = try await loadImageData(from: url)
                print("📥 SmartImageLoader: Received \(data.count) bytes for: \(url)")
                
                if data.count == 0 {
                    print("⚠️ SmartImageLoader: Received empty data for: \(url)")
                    await MainActor.run {
                        self.isLoading = false
                    }
                    return
                }
                
                let uiImage = UIImage(data: data)
                if uiImage == nil {
                    print("⚠️ SmartImageLoader: Failed to create UIImage from data for: \(url)")
                    await MainActor.run {
                        self.isLoading = false
                    }
                    return
                }
                
                await MainActor.run {
                    self.image = uiImage
                    self.isLoading = false
                    ImageCache.shared.setImage(uiImage!, forKey: url)
                    print("💾 SmartImageLoader: Successfully cached image for: \(url)")
                }
            } catch {
                print("❌ SmartImageLoader: Failed to load image for \(url): \(error)")
                await MainActor.run {
                    self.isLoading = false
                }
            }
        }
    }
    
    private func loadImageData(from urlString: String) async throws -> Data {
        var fullURLString = urlString
        
        if !urlString.hasPrefix("http") {
            let baseURL = "http://192.168.1.100:8080"
            fullURLString = baseURL + urlString
            print("🔗 SmartImageLoader: Converting relative URL '\(urlString)' to full URL '\(fullURLString)'")
        } else {
            print("🔗 SmartImageLoader: Using absolute URL: '\(urlString)'")
        }
        
        guard let url = URL(string: fullURLString) else {
            print("❌ SmartImageLoader: Invalid URL: '\(fullURLString)'")
            throw URLError(.badURL)
        }
        
        print("🌐 SmartImageLoader: Making request to: \(url)")
        let (data, response) = try await URLSession.shared.data(from: url)
        
        if let httpResponse = response as? HTTPURLResponse {
            print("📡 SmartImageLoader: HTTP response status: \(httpResponse.statusCode)")
            if httpResponse.statusCode != 200 {
                print("⚠️ SmartImageLoader: HTTP error status: \(httpResponse.statusCode)")
            }
        }
        
        return data
    }
}
