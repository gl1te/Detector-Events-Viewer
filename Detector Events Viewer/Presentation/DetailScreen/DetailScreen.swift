//
//  DetailScreen.swift
//  Detector Events Viewer
//
//  Created by Логунов Даниил on 8/5/25.
//

import SwiftUI

struct DetailScreen: View {
    let item: FeedItem
    let repository: ServerRepository
    @State private var fullImage: UIImage? = nil
    
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(alignment: .leading) {
            GeometryReader { geo in
                let side = geo.size.width
                ZStack {
                    if let fullImage = fullImage {
                        Image(uiImage: fullImage)
                            .resizable()
                            .interpolation(.high)
                            .antialiased(true)
                            .scaledToFill()
                            .frame(width: side, height: side)
                            .clipped()
                    } else if let thumbnailData = item.thumbnail, let thumbnailImage = UIImage(data: thumbnailData) {
                        Image(uiImage: thumbnailImage)
                            .resizable()
                            .interpolation(.high)
                            .scaledToFill()
                            .frame(width: side, height: side)
                            .clipped()
                            .opacity(0.8)
                    } else {
                        Rectangle()
                            .fill(Color.gray.opacity(0.12))
                            .frame(width: side, height: side)
                            .overlay(
                                Image(systemName: "photo")
                                    .font(.system(size: 48))
                                    .foregroundColor(.gray)
                            )
                    }

                }
            }
            .frame(height: UIScreen.main.bounds.width)
            
            Text(item.title)
                .font(.title)
                .fontWeight(.semibold)
                .foregroundColor(.black)
                .padding(.horizontal)
            
            Spacer()
                .frame(height: 10)
            
            HStack {
                Text("Origin:")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.black.opacity(0.8))
                
                Text(item.origin ?? "-")
                    .font(.system(size: 18))
                    .foregroundColor(.black.opacity(0.8))
            }
            .padding(.horizontal)
            
            Spacer()
                .frame(height: 5)
            
            HStack {
                Text("Event Type:")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.black.opacity(0.8))
                
                Text(item.eventType ?? "—")
                    .font(.system(size: 18))
                    .foregroundColor(.black.opacity(0.8))
            }
            .padding(.horizontal)
            
            Spacer()
                .frame(height: 10)
            
            Text(Self.dateFormatter.string(from: item.timestamp))
                .font(.system(size: 18))
                .foregroundColor(.black.opacity(0.8))
                .padding(.horizontal)
            
            Spacer()
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: {
                    dismiss()
                }) {
                    Image("back_icon")
                        .resizable()
                        .scaledToFit()
                        .scaleEffect(x: -1, y: 1)
                        .frame(width: 22, height: 22)
                }
            }
            
            ToolbarItem(placement: .principal) {
                Text("Event Detail")
                    .font(.title2)
                    .fontWeight(.semibold)
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbarColorScheme(.light, for: .navigationBar)
        .task {
            await loadFullImage()
        }
    }
}

extension DetailScreen {
    private static let dateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "dd.MM.yyyy HH:mm:ss"
        return df
    }()
    
    private func loadFullImage() async {
        // Миниатюра уже в высоком качестве (1920x1080), просто устанавливаем её
        if let thumbnailData = item.thumbnail, let thumbnailImage = UIImage(data: thumbnailData) {
            await MainActor.run {
                self.fullImage = thumbnailImage
                print("✅ DetailScreen: Установлено высококачественное изображение из миниатюры")
            }
        }
    }
    

}
