//
//  CameraDTO.swift
//  Detector Events Viewer
//
//  Created by Assistant on 8/13/25.
//

import Foundation

struct CameraListResponseDTO: Decodable {
    let cameras: [CameraDTO]
    
    init(from decoder: Decoder) throws {
        let container = try? decoder.singleValueContainer()
        if let arr = try? container?.decode([CameraDTO].self) {
            self.cameras = arr
            return
        }
        let keyed = try decoder.container(keyedBy: DynamicCodingKey.self)
        if let nested = try? keyed.decode([CameraDTO].self, forKey: DynamicCodingKey("cameras")) {
            self.cameras = nested
        } else {
            self.cameras = []
        }
    }
}

struct CameraDTO: Decodable {
    let videoSourceId: String?
    let displayName: String?
    let displayId: String?
    let videoStreamsAccessPoints: [String]?
    let detectors: [DetectorInfo]?
    
    enum CodingKeys: String, CodingKey {
        case videoSourceId
        case id
        case source
        case accessPoint
        case displayName
        case displayId
        case videoStreams
        case detectors
    }
    
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let vs = (try? c.decode(String.self, forKey: .videoSourceId))
            ?? (try? c.decode(String.self, forKey: .id))
            ?? (try? c.decode(String.self, forKey: .source))
            ?? (try? c.decode(String.self, forKey: .accessPoint))
        self.videoSourceId = vs
        self.displayName = try? c.decode(String.self, forKey: .displayName)
        self.displayId = try? c.decode(String.self, forKey: .displayId)
        if let vsArr = try? c.decode([VideoStreamInfo].self, forKey: .videoStreams) {
            self.videoStreamsAccessPoints = vsArr.compactMap { $0.accessPoint }
        } else {
            self.videoStreamsAccessPoints = nil
        }
        self.detectors = try? c.decode([DetectorInfo].self, forKey: .detectors)
    }
}

private struct VideoStreamInfo: Decodable {
    let accessPoint: String?
}

struct DetectorInfo: Decodable {
    let type: String?
}

struct DynamicCodingKey: CodingKey {
    var stringValue: String
    var intValue: Int?
    init?(intValue: Int) { return nil }
    init?(stringValue: String) { self.stringValue = stringValue }
    init(_ string: String) { self.stringValue = string }
}

