//
//  Entity+CoreDataClass.swift
//  GeologicalEvents
//
//  Created by Raunak Deb on 4/15/24.
//
//

import Foundation
import CoreData


public class Entity: NSManagedObject {
    
    @NSManaged public var title: String?
    @NSManaged public var category: String?
    @NSManaged public var id: String?
    @NSManaged public var closed: String?

}
extension Entity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Entity> {
        return NSFetchRequest<Entity>(entityName: "Entity")
    }

    

}

extension Entity : Identifiable {

}
