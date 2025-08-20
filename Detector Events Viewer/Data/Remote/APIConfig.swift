//
//  APIConfig.swift
//  Detector Events Viewer
//
//  Created by Логунов Даниил on 8/13/25.
//
import Foundation

public struct APIConfig {
    public let baseURL: URL
    public let username: String
    public let password: String
    public var requestTimeout: TimeInterval = 10.0 // seconds
    public var allowInvalidSSLCertificates: Bool = false
    
    public init(baseURL: URL, username: String, password: String, requestTimeout: TimeInterval = 10.0, allowInvalidSSLCertificates: Bool = false) {
        self.baseURL = baseURL
        self.username = username
        self.password = password
        self.requestTimeout = requestTimeout
        self.allowInvalidSSLCertificates = allowInvalidSSLCertificates
    }
}
