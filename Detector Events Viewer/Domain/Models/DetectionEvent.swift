//
//  DetectionEvent.swift
//  Detector Events Viewer
//
//  Created by Логунов Даниил on 8/13/25.
//
import Foundation

public struct DetectionEvent: Identifiable {
    public let id: String?
    public let origin: String?
    public let source: String?
    public let timestamp: Date
    public let type: String
    public let alertState: String?
    public let durationSeconds: Double?
    public let rectangles: [CGRect]?
    public let extra: [String: String]?
}
