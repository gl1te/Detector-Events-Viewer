//
//  GetDetectionsUseCase.swift
//  Detector Events Viewer
//
//  Created by Логунов Даниил on 8/13/25.
//
import Foundation

public final class GetDetectionsUseCase {
    private let repo: ServerRepository
    public init(repo: ServerRepository) { self.repo = repo }
    public func execute(videosourceId: String? = nil, hostname: String? = nil, start: Date, end: Date, limit: Int? = nil, offset: Int? = nil, type: String? = nil, join: Bool? = nil) async throws -> (events: [DetectionEvent], more: Bool) {
        return try await repo.fetchDetections(videosourceId: videosourceId, hostname: hostname, start: start, end: end, limit: limit, offset: offset, type: type, join: join, limitToArchive: nil, archive: nil)
    }
}
