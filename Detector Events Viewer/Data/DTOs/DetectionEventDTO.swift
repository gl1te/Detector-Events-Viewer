//
//  DetectionEventDTO.swift
//  Detector Events Viewer
//
//  Created by Логунов Даниил on 8/13/25.
//
import Foundation

struct DetectionEventDTO: Decodable {
    let alertState: String?
    let extra: [ExtraDTO]?
    let id: String?
    let origin: String?
    let rectangles: [RectangleDTO]?
    let source: String?
    let timestamp: String?
    let type: String?
    let duration: String?
}
