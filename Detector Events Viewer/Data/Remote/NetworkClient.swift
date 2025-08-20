//
//  NetworkClient.swift
//  Detector Events Viewer
//
//  Created by Логунов Даниил on 8/13/25.
//
import Foundation

public final class NetworkClient: NSObject, URLSessionDelegate {
    private let config: APIConfig
    private lazy var session: URLSession = {
        let sessionConfig = URLSessionConfiguration.default
        sessionConfig.timeoutIntervalForRequest = config.requestTimeout
        sessionConfig.timeoutIntervalForResource = config.requestTimeout
        return URLSession(configuration: sessionConfig, delegate: self, delegateQueue: nil)
    }()
    private let authorizationHeader: String
    
    public init(config: APIConfig) {
        self.config = config
        let credentialString = "\(config.username):\(config.password)"
        if let data = credentialString.data(using: .utf8) {
            self.authorizationHeader = "Basic " + data.base64EncodedString()
        } else {
            self.authorizationHeader = ""
        }
    }
    
    // MARK: - URLSessionDelegate (для самоподписанных сертификатов при https)
    public func urlSession(_ session: URLSession, didReceive challenge: URLAuthenticationChallenge, completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void) {
        guard config.allowInvalidSSLCertificates, challenge.protectionSpace.authenticationMethod == NSURLAuthenticationMethodServerTrust, let serverTrust = challenge.protectionSpace.serverTrust else {
            completionHandler(.performDefaultHandling, nil)
            return
        }
        let credential = URLCredential(trust: serverTrust)
        completionHandler(.useCredential, credential)
    }
    
    private func makeRequest(path: String, method: String = "GET", queryItems: [URLQueryItem]? = nil, extraHeaders: [String: String]? = nil) throws -> URLRequest {
        guard var components = URLComponents(url: config.baseURL, resolvingAgainstBaseURL: false) else {
            throw NetworkError.invalidURL
        }
    
        let resolvedPath: String
        if path.hasPrefix("/") {
            resolvedPath = path
        } else {
            resolvedPath = "/" + path
        }
        components.path = (components.path.isEmpty ? "" : components.path) + resolvedPath
        components.queryItems = queryItems
        guard let url = components.url else { throw NetworkError.invalidURL }
        var req = URLRequest(url: url)
        req.httpMethod = method
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        req.setValue(authorizationHeader, forHTTPHeaderField: "Authorization")
        extraHeaders?.forEach { req.setValue($0.value, forHTTPHeaderField: $0.key) }
        req.timeoutInterval = config.requestTimeout
        print(req)
        return req
    }
    
    public func performRequest<T: Decodable>(_ path: String, queryItems: [URLQueryItem]? = nil, responseType: T.Type, method: String = "GET", extraHeaders: [String: String]? = nil) async throws -> T {
        let request = try makeRequest(path: path, method: method, queryItems: queryItems, extraHeaders: extraHeaders)
        do {
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse else {
                throw NetworkError.emptyResponse
            }
            if (200..<300).contains(http.statusCode) {
                do {
                    let decoder = JSONDecoder()
                    decoder.dateDecodingStrategy = .custom(DateFormatterHelper.jsonDecoderDateStrategy)
                    return try decoder.decode(T.self, from: data)
                } catch {
                    throw NetworkError.decodingError(error)
                }
            } else if http.statusCode == 404 {
                throw NetworkError.httpError(statusCode: http.statusCode, data: data)
            } else {
                throw NetworkError.httpError(statusCode: http.statusCode, data: data)
            }
        } catch let urlError as URLError {
            // Разруливаем ATS (-1022) и реальные таймауты
            if urlError.code == .appTransportSecurityRequiresSecureConnection {
                throw NetworkError.other(urlError)
            }
            if urlError.code == .timedOut || urlError.code == .cannotConnectToHost || urlError.code == .networkConnectionLost || urlError.code == .notConnectedToInternet {
                throw NetworkError.timeout
            }
            throw NetworkError.other(urlError)
        } catch {
            throw NetworkError.other(error)
        }
    }
    
    public func performRequestForData(_ path: String, queryItems: [URLQueryItem]? = nil, method: String = "GET", extraHeaders: [String: String]? = nil) async throws -> Data {
        let request = try makeRequest(path: path, method: method, queryItems: queryItems, extraHeaders: extraHeaders)
        do {
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse else {
                throw NetworkError.emptyResponse
            }
            if (200..<300).contains(http.statusCode) {
                return data
            } else {
                throw NetworkError.httpError(statusCode: http.statusCode, data: data)
            }
        } catch let urlError as URLError {
            if urlError.code == .appTransportSecurityRequiresSecureConnection {
                throw NetworkError.other(urlError)
            }
            if urlError.code == .timedOut || urlError.code == .cannotConnectToHost || urlError.code == .networkConnectionLost || urlError.code == .notConnectedToInternet {
                throw NetworkError.timeout
            }
            throw NetworkError.other(urlError)
        } catch {
            throw NetworkError.other(error)
        }
    }
}
