//
//  GetServerVersionUseCase.swift
//  Detector Events Viewer
//
//  Created by Логунов Даниил on 8/13/25.
//


public final class GetServerVersionUseCase {
    private let repo: ServerRepository
    public init(repo: ServerRepository) { self.repo = repo }
    public func execute() async throws -> ServerVersion {
        return try await repo.fetchServerVersion()
    }
}