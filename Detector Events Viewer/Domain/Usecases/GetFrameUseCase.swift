//
//  GetFrameUseCase.swift
//  Detector Events Viewer
//
//  Created by Логунов Даниил on 8/13/25.
//
import Foundation

public final class GetFrameUseCase {
    private let repo: ServerRepository
    public init(repo: ServerRepository) { self.repo = repo }
    public func execute(
        videosourceId: String,
        startTime: Date,
        thresholdMillis: Int? = nil,
        width: Int? = nil,
        height: Int? = nil,
        left: Int? = nil,
        top: Int? = nil,
        right: Int? = nil,
        bottom: Int? = nil,
        archive: Bool? = nil
    ) async throws -> Data {
        return try await repo.fetchFrame(
            videosourceId: videosourceId,
            startTime: startTime,
            thresholdMillis: thresholdMillis,
            width: width,
            height: height,
            left: nil,
            top: nil,
            right: nil,
            bottom: nil,
            archive: nil
        )
    }
}
