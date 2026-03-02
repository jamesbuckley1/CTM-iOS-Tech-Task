//
//  MockCacheService.swift
//  JamesBuckleyCTM
//
//  Created by James Buckley on 01/03/2026.
//

import Foundation
@testable import JamesBuckleyCTM

final class MockCacheService: CacheServiceProtocol {
    
    var storage: [String: Data] = [:]
    var shouldFailOnSave = false
    var shouldFailOnLoad = false
    
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    
    func save<T: Encodable>(_ data: T, forKey key: String) throws {
        if shouldFailOnSave { throw CacheService.Error.notFound }
        storage[key] = try encoder.encode(data)
    }
    
    func load<T: Decodable>(forKey key: String) throws -> T {
        if shouldFailOnLoad { throw CacheService.Error.notFound }
        guard let data = storage[key] else { throw CacheService.Error.notFound }
        return try decoder.decode(T.self, from: data)
    }
    
    func remove(forKey key: String) throws {
        storage.removeValue(forKey: key)
    }
}
