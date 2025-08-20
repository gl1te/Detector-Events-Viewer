//
//  ImageCache.swift
//  Detector Events Viewer
//
//  Created by Логунов Даниил on 8/20/25.
//


import Foundation
import UIKit

public final class ImageCache {
    public static let shared = ImageCache()
    
    private let cache = NSCache<NSString, CachedImage>()
    private let queue = DispatchQueue(label: "com.detector.imagecache", qos: .userInitiated)
    private let maxMemoryCost: Int
    private let maxDiskSize: Int // в байтах
    
    public init(maxMemoryCost: Int = 50 * 1024 * 1024, // 50 MB
                maxDiskSize: Int = 200 * 1024 * 1024) { // 200 MB
        self.maxMemoryCost = maxMemoryCost
        self.maxDiskSize = maxDiskSize
        
        cache.totalCostLimit = maxMemoryCost
        cache.countLimit = 100 // максимум 100 изображений в памяти
        
        // Очистка при получении уведомления о нехватке памяти
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleMemoryWarning),
            name: UIApplication.didReceiveMemoryWarningNotification,
            object: nil
        )
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    // MARK: - Public Methods
    
    public func setImage(_ image: UIImage, forKey key: String) {
        queue.async { [weak self] in
            guard let self = self else { return }
            
            let cachedImage = CachedImage(image: image, timestamp: Date())
            let cost = self.calculateMemoryCost(for: image)
            
            self.cache.setObject(cachedImage, forKey: key as NSString, cost: cost)
            self.saveToDisk(image: image, forKey: key)
        }
    }
    
    public func getImage(forKey key: String) -> UIImage? {
        // Сначала проверяем память
        if let cachedImage = cache.object(forKey: key as NSString) {
            // Обновляем время последнего доступа
            cachedImage.timestamp = Date()
            return cachedImage.image
        }
        
        // Если нет в памяти, загружаем с диска
        if let image = loadFromDisk(forKey: key) {
            // Кэшируем в память
            let cachedImage = CachedImage(image: image, timestamp: Date())
            let cost = calculateMemoryCost(for: image)
            cache.setObject(cachedImage, forKey: key as NSString, cost: cost)
            return image
        }
        
        return nil
    }
    
    public func removeImage(forKey key: String) {
        queue.async { [weak self] in
            guard let self = self else { return }
            
            self.cache.removeObject(forKey: key as NSString)
            self.removeFromDisk(forKey: key)
        }
    }
    
    public func clearMemoryCache() {
        queue.async { [weak self] in
            self?.cache.removeAllObjects()
        }
    }
    
    public func clearAllCaches() {
        queue.async { [weak self] in
            guard let self = self else { return }
            
            self.cache.removeAllObjects()
            self.clearDiskCache()
        }
    }
    
    public func getCacheSize() -> (memory: Int, disk: Int) {
        let memorySize = 0 // NSCache не предоставляет totalCost
        let diskSize = getDiskCacheSize()
        return (memory: memorySize, disk: diskSize)
    }
    
    // MARK: - Private Methods
    
    private func calculateMemoryCost(for image: UIImage) -> Int {
        guard let cgImage = image.cgImage else { return 0 }
        let bytesPerRow = cgImage.bytesPerRow
        let height = cgImage.height
        return bytesPerRow * height
    }
    
    private func saveToDisk(image: UIImage, forKey key: String) {
        guard let data = image.jpegData(compressionQuality: 0.8) else { return }
        
        let fileManager = FileManager.default
        guard let cacheDirectory = fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first else { return }
        
        let imageCacheDirectory = cacheDirectory.appendingPathComponent("ImageCache")
        
        do {
            if !fileManager.fileExists(atPath: imageCacheDirectory.path) {
                try fileManager.createDirectory(at: imageCacheDirectory, withIntermediateDirectories: true)
            }
            
            let fileURL = imageCacheDirectory.appendingPathComponent(key.addingPercentEncoding(withAllowedCharacters: .urlHostAllowed) ?? key)
            try data.write(to: fileURL)
            
            // Проверяем размер дискового кэша и очищаем если нужно
            checkAndCleanDiskCache()
        } catch {
            print("Failed to save image to disk: \(error)")
        }
    }
    
    private func loadFromDisk(forKey key: String) -> UIImage? {
        let fileManager = FileManager.default
        guard let cacheDirectory = fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first else { return nil }
        
        let imageCacheDirectory = cacheDirectory.appendingPathComponent("ImageCache")
        let fileURL = imageCacheDirectory.appendingPathComponent(key.addingPercentEncoding(withAllowedCharacters: .urlHostAllowed) ?? key)
        
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        return UIImage(data: data)
    }
    
    private func removeFromDisk(forKey key: String) {
        let fileManager = FileManager.default
        guard let cacheDirectory = fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first else { return }
        
        let imageCacheDirectory = cacheDirectory.appendingPathComponent("ImageCache")
        let fileURL = imageCacheDirectory.appendingPathComponent(key.addingPercentEncoding(withAllowedCharacters: .urlHostAllowed) ?? key)
        
        try? fileManager.removeItem(at: fileURL)
    }
    
    private func checkAndCleanDiskCache() {
        let currentSize = getDiskCacheSize()
        guard currentSize > maxDiskSize else { return }
        
        // Если превышен лимит, удаляем старые файлы
        let fileManager = FileManager.default
        guard let cacheDirectory = fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first else { return }
        
        let imageCacheDirectory = cacheDirectory.appendingPathComponent("ImageCache")
        
        do {
            let files = try fileManager.contentsOfDirectory(at: imageCacheDirectory, includingPropertiesForKeys: [.creationDateKey])
            let sortedFiles = files.sorted { file1, file2 in
                let date1 = (try? file1.resourceValues(forKeys: [.creationDateKey]))?.creationDate ?? Date.distantPast
                let date2 = (try? file2.resourceValues(forKeys: [.creationDateKey]))?.creationDate ?? Date.distantPast
                return date1 < date2
            }
            
            // Удаляем старые файлы пока не достигнем нужного размера
            for file in sortedFiles {
                try fileManager.removeItem(at: file)
                if getDiskCacheSize() <= maxDiskSize / 2 { // Оставляем половину от лимита
                    break
                }
            }
        } catch {
            print("Failed to clean disk cache: \(error)")
        }
    }
    
    private func getDiskCacheSize() -> Int {
        let fileManager = FileManager.default
        guard let cacheDirectory = fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first else { return 0 }
        
        let imageCacheDirectory = cacheDirectory.appendingPathComponent("ImageCache")
        
        do {
            let files = try fileManager.contentsOfDirectory(at: imageCacheDirectory, includingPropertiesForKeys: [.fileSizeKey])
            return try files.reduce(0) { total, file in
                let resourceValues = try file.resourceValues(forKeys: [.fileSizeKey])
                let size = resourceValues.fileSize ?? 0
                return total + size
            }
        } catch {
            return 0
        }
    }
    
    private func clearDiskCache() {
        let fileManager = FileManager.default
        guard let cacheDirectory = fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first else { return }
        
        let imageCacheDirectory = cacheDirectory.appendingPathComponent("ImageCache")
        
        do {
            try fileManager.removeItem(at: imageCacheDirectory)
        } catch {
            print("Failed to clear disk cache: \(error)")
        }
    }
    
    @objc private func handleMemoryWarning() {
        clearMemoryCache()
    }
}

// MARK: - CachedImage Class

private final class CachedImage {
    let image: UIImage
    var timestamp: Date
    
    init(image: UIImage, timestamp: Date) {
        self.image = image
        self.timestamp = timestamp
    }
}

// MARK: - ImageCache Extension for Convenience

extension ImageCache {
    public func setImage(_ image: UIImage, forKey key: String, completion: (() -> Void)? = nil) {
        setImage(image, forKey: key)
        completion?()
    }
    
    public func getImage(forKey key: String, completion: @escaping (UIImage?) -> Void) {
        queue.async { [weak self] in
            let image = self?.getImage(forKey: key)
            DispatchQueue.main.async {
                completion(image)
            }
        }
    }
    
    public func hasImage(forKey key: String) -> Bool {
        return cache.object(forKey: key as NSString) != nil || loadFromDisk(forKey: key) != nil
    }
}
