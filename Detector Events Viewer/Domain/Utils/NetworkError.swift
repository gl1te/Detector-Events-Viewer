//
//  NetworkError.swift
//  Detector Events Viewer
//
//  Created by Логунов Даниил on 8/13/25.
//

import Foundation

public enum NetworkError: Error {
    case invalidURL
    case httpError(statusCode: Int, data: Data?)
    case decodingError(Error)
    case timeout
    case emptyResponse
    case other(Error)
}
