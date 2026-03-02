//
//  CacheServiceProtocol.swift
//  JamesBuckleyCTM
//
//  Created by James Buckley on 01/03/2026.
//

import Foundation

protocol CacheServiceProtocol {
    func save<T: Encodable>(_ data: T, forKey key: String) throws
    func load<T: Decodable>(forKey key: String) throws -> T
    func remove(forKey key: String) throws
}
