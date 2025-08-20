//
//  ServerRepository.swift
//  Detector Events Viewer
//
//  Created by Логунов Даниил on 8/13/25.
//
import Foundation

public protocol ServerRepository {
    func fetchServerVersion() async throws -> ServerVersion
    func fetchDetections(videosourceId: String?, hostname: String?, start: Date, end: Date, limit: Int?, offset: Int?, type: String?, join: Bool?, limitToArchive: Bool?, archive: String?) async throws -> (events: [DetectionEvent], more: Bool)
    func fetchFrame(videosourceId: String, startTime: Date, thresholdMillis: Int?, width: Int?, height: Int?, left: Double?, top: Double?, right: Double?, bottom: Double?, archive: String?) async throws -> Data
    func fetchFrameTimestamps(videosourceId: String, start: Date, end: Date, limit: Int?) async throws -> FrameTimestamps
    func fetchLatestDetections(limit: Int, offset: Int, type: String?, join: Bool?) async throws -> (events: [DetectionEvent], more: Bool)
    func fetchCameras(filter: String?, limit: Int) async throws -> [CameraInfo]
    func fetchLatestFrameTimestamps(videosourceId: String, limit: Int) async throws -> FrameTimestamps
    func fetchLatestDetectionsForCamera(videosourceId: String, limit: Int, offset: Int?, join: Bool?) async throws -> (events: [DetectionEvent], more: Bool)
    func fetchDetectionsForCameraInRange(videosourceId: String, start: Date, end: Date, limit: Int, join: Bool?) async throws -> (events: [DetectionEvent], more: Bool)
    func createImageURL(videosourceId: String, timestamp: Date, width: Int, height: Int) -> String
}
