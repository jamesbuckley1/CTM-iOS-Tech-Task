//
//  NetworkService.swift
//  JamesBuckleyCTM
//
//  Created by James Buckley on 01/03/2026.
//

import Foundation

final class NetworkService: NetworkServiceProtocol {
    
    enum Error: LocalizedError {
        case invalidURL
        case invalidResponse
        case requestFailed(statusCode: Int)
        case decodingFailed(Swift.Error)
        case unknown(Swift.Error)
        
        var errorDescription: String? {
            switch self {
            case .invalidURL:
                return "Invalid URL"
            case .invalidResponse:
                return "Invalid server response"
            case .requestFailed(let code):
                return "Request failed with status code: \(code)"
            case .decodingFailed:
                return "Failed to decode response"
            case .unknown(let error):
                return error.localizedDescription
            }
        }
    }
    
    private let baseURL: String
    private let session: URLSession
    private let decoder: JSONDecoder
    
    init(
        baseURL: String = "https://openlibrary.org",
        session: URLSession? = nil,
        decoder: JSONDecoder = JSONDecoder()
    ) {
        self.baseURL = baseURL
        self.decoder = decoder
        
        if let session {
            self.session = session
        } else {
            let config = URLSessionConfiguration.default
            config.timeoutIntervalForResource = 10
            config.waitsForConnectivity = false
            self.session = URLSession(configuration: config)
        }
    }
    
    func fetch<T: Decodable>(
        from endpoint: String,
        queryItems: [URLQueryItem]? = nil
    ) async throws -> T {
        
        guard var components = URLComponents(string: baseURL + endpoint) else {
            throw NetworkService.Error.invalidURL
        }
        
        components.queryItems = queryItems
        
        guard let url = components.url,
              url.scheme == "http" || url.scheme == "https" else {
            throw NetworkService.Error.invalidURL
        }
        
        let data: Data
        let response: URLResponse
        
        do {
            (data, response) = try await session.data(from: url)
        } catch {
            throw NetworkService.Error.unknown(error)
        }
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkService.Error.invalidResponse
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw NetworkService.Error.requestFailed(statusCode: httpResponse.statusCode)
        }
        
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw NetworkService.Error.decodingFailed(error)
        }
    }
}
