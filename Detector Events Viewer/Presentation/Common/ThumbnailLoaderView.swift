//
//  ThumbnailLoaderView.swift
//  Detector Events Viewer
//
//  Created by Логунов Даниил on 9/2/25.
//
import SwiftUI

import SwiftUI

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
                let cleanVideoSourceId = videoSourceId.replacingOccurrences(of: "hosts/", with: "")
                image = try await repository.fetchThumbnail(videosourceId: cleanVideoSourceId, timestamp: timestamp, width: 160, height: 90)
            } catch {
                loadError = error
                print("Thumbnail load error for \(videoSourceId) at \(timestamp): \(error.localizedDescription)")
            }
            isLoading = false
        }
    }
}
