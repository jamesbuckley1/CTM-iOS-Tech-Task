//
//  CacheService.swift
//  JamesBuckleyCTM
//
//  Created by James Buckley on 01/03/2026.
//

import Foundation
import CoreData

final class CacheService: CacheServiceProtocol {

    enum Error: LocalizedError {
        case notFound
        
        var errorDescription: String? {
            switch self {
            case .notFound:
                return "No cached data found"
            }
        }
    }
    
    private let container: NSPersistentContainer
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder
    
    init(
        containerName: String = "JamesBuckleyCTM",
        inMemory: Bool = false,
        encoder: JSONEncoder = JSONEncoder(),
        decoder: JSONDecoder = JSONDecoder()
    ) {
        self.encoder = encoder
        self.decoder = decoder
        
        container = NSPersistentContainer(name: containerName)
        
        if inMemory {
            let description = NSPersistentStoreDescription()
            description.type = NSInMemoryStoreType
            container.persistentStoreDescriptions = [description]
        }
        
        container.loadPersistentStores { _, error in
            if let error {
                print("Core Data failed to load: \(error.localizedDescription)")
            }
        }
        
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }
    
    private var context: NSManagedObjectContext {
        container.viewContext
    }
    
    func save<T: Encodable>(_ data: T, forKey key: String) throws {
        try remove(forKey: key)
        
        let encoded = try encoder.encode(data)
        let entity = CachedData(context: context)
        entity.key = key
        entity.data = encoded
        entity.timestamp = Date()
        
        try context.save()
    }
    
    func load<T: Decodable>(forKey key: String) throws -> T {
        let request: NSFetchRequest<CachedData> = CachedData.fetchRequest()
        request.predicate = NSPredicate(format: "key == %@", key)
        request.fetchLimit = 1
        
        guard let entity = try context.fetch(request).first,
              let data = entity.data else {
            throw CacheService.Error.notFound
        }
        
        return try decoder.decode(T.self, from: data)
    }
    
    func remove(forKey key: String) throws {
        let request: NSFetchRequest<CachedData> = CachedData.fetchRequest()
        request.predicate = NSPredicate(format: "key == %@", key)
        
        let results = try context.fetch(request)
        
        guard !results.isEmpty else { return }
        
        results.forEach { context.delete($0) }
        try context.save()
    }
}
