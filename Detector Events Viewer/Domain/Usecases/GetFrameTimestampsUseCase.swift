//
//  GetFrameTimestampsUseCase.swift
//  Detector Events Viewer
//
//  Created by Логунов Даниил on 8/13/25.
//
import Foundation

public final class GetFrameTimestampsUseCase {
    private let repo: ServerRepository
    public init(repo: ServerRepository) { self.repo = repo }
    public func execute(videosourceId: String, start: Date, end: Date, limit: Int? = nil) async throws -> FrameTimestamps {
        return try await repo.fetchFrameTimestamps(videosourceId: videosourceId, start: start, end: end, limit: limit)
    }
}
