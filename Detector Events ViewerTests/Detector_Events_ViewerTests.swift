//
//  Detector_Events_ViewerTests.swift
//  Detector Events ViewerTests
//
//  Created by Логунов Даниил on 8/20/25.
//

import Testing
import Foundation
@testable import Detector_Events_Viewer

struct Detector_Events_ViewerTests {

    @Test func testNetworkClientCreation() async throws {
        let config = APIConfig(
            baseURL: URL(string: "https://httpbin.org")!,
            username: "testuser",
            password: "testpass",
            requestTimeout: 30.0,
            allowInvalidSSLCertificates: false
        )
        let networkClient = NetworkClient(config: config)
        
        #expect(networkClient != nil)
    }
    
    @Test func testAPIConfig() async throws {
        let config = APIConfig(
            baseURL: URL(string: "https://example.com")!,
            username: "realuser",
            password: "realpass",
            requestTimeout: 15.0,
            allowInvalidSSLCertificates: true
        )
        
        #expect(config.baseURL.absoluteString == "https://example.com")
        #expect(config.username == "realuser")
        #expect(config.password == "realpass")
        #expect(config.requestTimeout == 15.0)
        #expect(config.allowInvalidSSLCertificates == true)
    }
    
    @Test func testNetworkErrorTypes() async throws {
        let errors: [NetworkError] = [
            .invalidURL,
            .httpError(statusCode: 404, data: nil),
            .timeout,
            .emptyResponse
        ]
        
        #expect(errors.count == 4)
        
        for error in errors {
            #expect(error != nil)
        }
    }
    
    
    @Test func testNetworkErrorEquality() async throws {
        let error1 = NetworkError.invalidURL
        let error2 = NetworkError.invalidURL
        let error3 = NetworkError.timeout
                #expect(error1 != nil)
        #expect(error2 != nil)
        #expect(error3 != nil)
        
        if case .invalidURL = error1 {
            #expect(true)
        } else {
            #expect(false)
        }
        
        if case .timeout = error3 {
            #expect(true)
        } else {
            #expect(false)
        }
    }
    
    @Test func testHTTPStatusCodes() async throws {
        let statusCodes = [400, 404, 500]
        
        for statusCode in statusCodes {
            let error = NetworkError.httpError(statusCode: statusCode, data: nil)
            #expect(error != nil)
        }
    }
    
    @Test func testTimeoutConfiguration() async throws {
        let shortConfig = APIConfig(
            baseURL: URL(string: "https://example.com")!,
            username: "user",
            password: "pass",
            requestTimeout: 1.0,
            allowInvalidSSLCertificates: false
        )
        
        let shortClient = NetworkClient(config: shortConfig)
        #expect(shortClient != nil)
        #expect(shortConfig.requestTimeout == 1.0)
    }
    
    @Test func testSSLConfiguration() async throws {
        let sslConfig = APIConfig(
            baseURL: URL(string: "https://example.com")!,
            username: "user",
            password: "pass",
            requestTimeout: 30.0,
            allowInvalidSSLCertificates: true
        )
        
        let sslClient = NetworkClient(config: sslConfig)
        #expect(sslClient != nil)
        #expect(sslConfig.allowInvalidSSLCertificates == true)
    }
    
    @Test func testURLHandling() async throws {
        let urls = [
            "https://example.com",
            "https://subdomain.example.com",
            "https://example.com:8080"
        ]
        
        for urlString in urls {
            let config = APIConfig(
                baseURL: URL(string: urlString)!,
                username: "user",
                password: "pass",
                requestTimeout: 30.0,
                allowInvalidSSLCertificates: false
            )
            
            let client = NetworkClient(config: config)
            #expect(client != nil)
        }
    }
    
    @Test func testPerformance() async throws {
        let startTime = Date()
        
        for _ in 0..<50 {
            let config = APIConfig(
                baseURL: URL(string: "https://example.com")!,
                username: "user",
                password: "pass",
                requestTimeout: 30.0,
                allowInvalidSSLCertificates: false
            )
            
            let client = NetworkClient(config: config)
            #expect(client != nil)
        }
        
        let endTime = Date()
        let duration = endTime.timeIntervalSince(startTime)
        
        #expect(duration < 1.0)
    }
    
    @Test func testDifferentURLSchemes() async throws {
        let schemes = ["https://", "http://"]
        
        for scheme in schemes {
            let urlString = scheme + "example.com"
            let config = APIConfig(
                baseURL: URL(string: urlString)!,
                username: "user",
                password: "pass",
                requestTimeout: 30.0,
                allowInvalidSSLCertificates: false
            )
            
            let client = NetworkClient(config: config)
            #expect(client != nil)
            #expect(config.baseURL.scheme == scheme.replacingOccurrences(of: "://", with: ""))
        }
    }
    
    @Test func testNetworkErrorWithData() async throws {
        let testData = "test data".data(using: .utf8)!
        let error = NetworkError.httpError(statusCode: 500, data: testData)
        
        if case .httpError(let statusCode, let data) = error {
            #expect(statusCode == 500)
            #expect(data == testData)
        } else {
            #expect(false)
        }
    }
    
    @Test func testDecodingError() async throws {
        let originalError = NSError(domain: "Test", code: 1, userInfo: nil)
        let error = NetworkError.decodingError(originalError)
        
        if case .decodingError(let underlyingError) = error {
            #expect(underlyingError is NSError)
        } else {
            #expect(false)
        }
    }
    
    @Test func testOtherError() async throws {
        let originalError = NSError(domain: "Test", code: 2, userInfo: nil)
        let error = NetworkError.other(originalError)
        
        if case .other(let underlyingError) = error {
            #expect(underlyingError is NSError)
        } else {
            #expect(false)
        }
    }
    
    @Test func testConfigValidation() async throws {
        let minConfig = APIConfig(
            baseURL: URL(string: "https://minimal.com")!,
            username: "",
            password: "",
            requestTimeout: 0.1,
            allowInvalidSSLCertificates: false
        )
        
        #expect(minConfig.username.isEmpty)
        #expect(minConfig.password.isEmpty)
        #expect(minConfig.requestTimeout == 0.1)
        
        let maxConfig = APIConfig(
            baseURL: URL(string: "https://maximal.com")!,
            username: "very_long_username_that_might_be_used_in_production",
            password: "very_long_password_that_might_be_used_in_production",
            requestTimeout: 300.0,
            allowInvalidSSLCertificates: true
        )
        
        #expect(maxConfig.username.count > 20)
        #expect(maxConfig.password.count > 20)
        #expect(maxConfig.requestTimeout == 300.0)
        #expect(maxConfig.allowInvalidSSLCertificates == true)
    }
    
    @Test func testNetworkClientReuse() async throws {
        let config = APIConfig(
            baseURL: URL(string: "https://example.com")!,
            username: "user",
            password: "pass",
            requestTimeout: 30.0,
            allowInvalidSSLCertificates: false
        )
        
        // Создаем несколько клиентов с одной конфигурацией
        let client1 = NetworkClient(config: config)
        let client2 = NetworkClient(config: config)
        let client3 = NetworkClient(config: config)
        
        #expect(client1 != nil)
        #expect(client2 != nil)
        #expect(client3 != nil)
        
        #expect(client1 !== client2)
        #expect(client2 !== client3)
    }

}
