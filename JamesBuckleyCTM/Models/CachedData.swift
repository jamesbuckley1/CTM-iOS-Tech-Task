//
//  CachedData.swift
//  JamesBuckleyCTM
//
//  Created by James Buckley on 01/03/2026.
//

import Foundation
import CoreData

@objc(CachedData)
public class CachedData: NSManagedObject {
    @NSManaged public var key: String?
    @NSManaged public var data: Data?
    @NSManaged public var timestamp: Date?
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<CachedData> {
        return NSFetchRequest<CachedData>(entityName: "CachedData")
    }
}
