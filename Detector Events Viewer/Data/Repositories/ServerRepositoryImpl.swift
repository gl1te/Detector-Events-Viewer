//
//  ServerRepositoryImpl.swift
//  Detector Events Viewer
//
//  Created by Логунов Даниил on 8/13/25.
//

import Foundation
import SwiftUI

public final class ServerRepositoryImpl: ServerRepository {
    private let client: NetworkClient
    
    public init(client: NetworkClient, prefix: String = "") {
        self.client = client
    }
    
    public func fetchThumbnail(videosourceId: String, timestamp: Date, width: Int = 160, height: Int = 90) async throws -> Image {
        let url = createImageURL(videosourceId: videosourceId, timestamp: timestamp, width: width, height: height)
        guard let url = url else {
            throw URLError(.badURL)
        }
        
        let data = try await client.performRequestForData(
            url.path,
            queryItems: url.query?.components(separatedBy: "&").compactMap { query in
                let parts = query.components(separatedBy: "=")
                guard parts.count == 2 else { return nil }
                return URLQueryItem(name: parts[0], value: parts[1])
            },
            method: "GET",
            extraHeaders: ["Accept": "image/jpeg"]
        )
        
        guard let uiImage = UIImage(data: data) else {
            throw URLError(.cannotDecodeContentData)
        }
        
        return Image(uiImage: uiImage)
    }
    
    public func fetchServerVersion() async throws -> ServerVersion {
        let path = "/product/version".replacingOccurrences(of: "//", with: "/")
        let dto: VersionDTO = try await client.performRequest(path, responseType: VersionDTO.self)
        return dto.toDomain()
    }
    
    public func fetchDetections(videosourceId: String? = nil, hostname: String? = nil, start: Date, end: Date, limit: Int? = nil, offset: Int? = nil, type: String? = nil, join: Bool? = nil, limitToArchive: Bool? = nil, archive: String? = nil) async throws -> (events: [DetectionEvent], more: Bool) {
        let startPath = DateFormatterHelper.formatForPath(start)
        let endPath = DateFormatterHelper.formatForPath(end)
        var pathBase = "/archive/events/detectors"
        if let vs = videosourceId {
            pathBase += "/\(vs)/\(endPath)/\(startPath)"
        } else if let host = hostname {
            pathBase += "/\(host)/\(endPath)/\(startPath)"
        } else {
            pathBase += "/\(endPath)/\(startPath)"
        }
        
        var query: [URLQueryItem] = []
        if let limit = limit { query.append(URLQueryItem(name: "limit", value: "\(limit)")) }
        if let offset = offset { query.append(URLQueryItem(name: "offset", value: "\(offset)")) }
        if let t = type { query.append(URLQueryItem(name: "type", value: t)) }
        if let j = join { query.append(URLQueryItem(name: "join", value: j ? "1" : "0")) }
        if let lta = limitToArchive { query.append(URLQueryItem(name: "limit_to_archive", value: lta ? "1" : "0")) } else {
            query.append(URLQueryItem(name: "limit_to_archive", value: "1"))
        }
        if let archive = archive { query.append(URLQueryItem(name: "archive", value: archive)) }
        let path = "\(pathBase)".replacingOccurrences(of: "//", with: "/")
        let dto: DetectionsResponseDTO = try await client.performRequest(path, queryItems: query.isEmpty ? nil : query, responseType: DetectionsResponseDTO.self)
        return dto.toDomain()
    }
    
    public func fetchLatestDetections(limit: Int = 50, offset: Int = 0, type: String? = nil, join: Bool? = true) async throws -> (events: [DetectionEvent], more: Bool) {
        var path = "/archive/events/detectors/past/future"
        path = path.replacingOccurrences(of: "//", with: "/")
        var query: [URLQueryItem] = [
            URLQueryItem(name: "limit", value: String(limit)),
            URLQueryItem(name: "offset", value: String(offset))
        ]
        if let t = type { query.append(URLQueryItem(name: "type", value: t)) }
        if let j = join { query.append(URLQueryItem(name: "join", value: j ? "1" : "0")) }
        query.append(URLQueryItem(name: "limit_to_archive", value: "1"))
        let dto: DetectionsResponseDTO = try await client.performRequest(path, queryItems: query, responseType: DetectionsResponseDTO.self)
        return dto.toDomain()
    }
    
    public func fetchLatestDetectionsForCamera(videosourceId: String, limit: Int = 1, offset: Int? = nil, join: Bool? = true) async throws -> (events: [DetectionEvent], more: Bool) {
        var path = "/archive/events/detectors/\(videosourceId)/past/future"
        path = path.replacingOccurrences(of: "//", with: "/")
        var query: [URLQueryItem] = [URLQueryItem(name: "limit", value: String(limit))]
        if let offset = offset { query.append(URLQueryItem(name: "offset", value: String(offset))) }
        if let j = join { query.append(URLQueryItem(name: "join", value: j ? "1" : "0")) }
        query.append(URLQueryItem(name: "limit_to_archive", value: "1"))
        let dto: DetectionsResponseDTO = try await client.performRequest(path, queryItems: query, responseType: DetectionsResponseDTO.self)
        return dto.toDomain()
    }
    
    public func fetchDetectionsForCameraInRange(videosourceId: String, start: Date, end: Date, limit: Int = 50, join: Bool? = true) async throws -> (events: [DetectionEvent], more: Bool) {
        let startPath = DateFormatterHelper.formatForPath(start)
        let endPath = DateFormatterHelper.formatForPath(end)
        var path = "/archive/events/detectors/\(videosourceId)/\(endPath)/\(startPath)"
        path = path.replacingOccurrences(of: "//", with: "/")
        var query: [URLQueryItem] = []
        query.append(URLQueryItem(name: "limit", value: String(limit)))
        if let j = join { query.append(URLQueryItem(name: "join", value: j ? "1" : "0")) }
        query.append(URLQueryItem(name: "limit_to_archive", value: "1"))
        let dto: DetectionsResponseDTO = try await client.performRequest(path, queryItems: query, responseType: DetectionsResponseDTO.self)
        return dto.toDomain()
    }
    
    public func fetchCameras(filter: String? = nil, limit: Int = 1000) async throws -> [CameraInfo] {
        let path = "/camera/list"
        var query: [URLQueryItem] = [URLQueryItem(name: "limit", value: String(limit))]
        if let f = filter { query.append(URLQueryItem(name: "filter", value: f)) }
        let resp: CameraListResponseDTO = try await client.performRequest(path, queryItems: query, responseType: CameraListResponseDTO.self)
        return resp.cameras.compactMap { dto in
            let vs = dto.videoStreamsAccessPoints?.first ?? dto.videoSourceId
            guard let vs = vs else { return nil }
            let hasDet = !(dto.detectors ?? []).isEmpty
            return CameraInfo(videoSourceId: vs, displayName: dto.displayName, displayId: dto.displayId, hasDetectors: hasDet)
        }
    }
    
    public func fetchFrame(videosourceId: String, startTime: Date, thresholdMillis: Int? = nil, width: Int? = nil, height: Int? = nil, left: Double? = nil, top: Double? = nil, right: Double? = nil, bottom: Double? = nil, archive: String? = nil) async throws -> Data {
        let startPath = DateFormatterHelper.formatForPath(startTime)
        var path = "/archive/media/\(videosourceId)/\(startPath)"
        path = "\(path)".replacingOccurrences(of: "//", with: "/")
        var query: [URLQueryItem] = []
        if let th = thresholdMillis { query.append(URLQueryItem(name: "threshold", value: "\(th)")) }
        if let w = width { query.append(URLQueryItem(name: "w", value: "\(w)")) }
        if let h = height { query.append(URLQueryItem(name: "h", value: "\(h)")) }
        if let l = left { query.append(URLQueryItem(name: "left", value: "\(l)")) }
        if let t = top { query.append(URLQueryItem(name: "top", value: "\(t)")) }
        if let r = right { query.append(URLQueryItem(name: "right", value: "\(r)")) }
        if let b = bottom { query.append(URLQueryItem(name: "bottom", value: "\(b)")) }
        if let arch = archive { query.append(URLQueryItem(name: "archive", value: arch)) }
        return try await client.performRequestForData(path, queryItems: query.isEmpty ? nil : query, method: "GET", extraHeaders: ["Accept": "image/jpeg"])
    }
    
    public func fetchFrameTimestamps(videosourceId: String, start: Date, end: Date, limit: Int? = nil) async throws -> FrameTimestamps {
        let startPath = DateFormatterHelper.formatForPath(start)
        let endPath = DateFormatterHelper.formatForPath(end)
        var path = "/archive/contents/frames/\(videosourceId)/\(endPath)/\(startPath)"
        path = "\(path)".replacingOccurrences(of: "//", with: "/")
        var query: [URLQueryItem] = []
        if let l = limit { query.append(URLQueryItem(name: "limit", value: "\(l)")) }
        let dto = try await client.performRequest(path, queryItems: query.isEmpty ? nil : query, responseType: FramesResponseDTO.self)
        return dto.toDomain()
    }
    
    public func fetchLatestFrameTimestamps(videosourceId: String, limit: Int = 1) async throws -> FrameTimestamps {
        var path = "/archive/contents/frames/\(videosourceId)/past/future"
        path = "\(path)".replacingOccurrences(of: "//", with: "/")
        var query: [URLQueryItem] = []
        query.append(URLQueryItem(name: "limit", value: String(limit)))
        let dto = try await client.performRequest(path, queryItems: query, responseType: FramesResponseDTO.self)
        return dto.toDomain()
    }
    
    public func createImageURL(videosourceId: String, timestamp: Date, width: Int = 80, height: Int = 45) -> URL? {
        let startPath = DateFormatterHelper.formatForPath(timestamp)
        var path = "/archive/media/\(videosourceId)/\(startPath)"
        path = path.replacingOccurrences(of: "//", with: "/")
        
        var queryItems: [String] = []
        queryItems.append("w=\(width)")
        queryItems.append("h=\(height)")
        
        let queryString = queryItems.joined(separator: "&")
        let fullURLString = "http://148.251.183.252:80\(path)?\(queryString)"
        return URL(string: fullURLString)
    }
}
