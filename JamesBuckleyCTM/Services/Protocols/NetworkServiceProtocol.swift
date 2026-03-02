//
//  NetworkServiceProtocol.swift
//  JamesBuckleyCTM
//
//  Created by James Buckley on 01/03/2026.
//

import Foundation

protocol NetworkServiceProtocol {
    func fetch<T: Decodable>(from endpoint: String, queryItems: [URLQueryItem]?) async throws -> T
}

extension NetworkServiceProtocol {
    func fetch<T: Decodable>(from endpoint: String) async throws -> T {
        try await fetch(from: endpoint, queryItems: nil)
    }
}
