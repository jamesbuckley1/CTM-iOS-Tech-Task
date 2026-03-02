//
//  MockNetworkService.swift
//  JamesBuckleyCTM
//
//  Created by James Buckley on 01/03/2026.
//

import Foundation
@testable import JamesBuckleyCTM

final class MockNetworkService: NetworkServiceProtocol {
    
    var result: Result<Any, Swift.Error>?
    
    func fetch<T: Decodable>(
        from endpoint: String,
        queryItems: [URLQueryItem]?
    ) async throws -> T {
        guard let result else {
            throw NetworkService.Error.unknown(NSError(domain: "No result set", code: -1))
        }
        
        switch result {
        case .success(let data):
            guard let typed = data as? T else {
                throw NetworkService.Error.decodingFailed(NSError(domain: "Type mismatch", code: -1))
            }
            return typed
        case .failure(let error):
            throw error
        }
    }
}
