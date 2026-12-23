//
//  Item .swift
//  Todoey
//
//  Created by Gopal Kumar on 22/12/26.
//  Copyright © 2026 App Brewery. All rights reserved.
//

import Foundation
import RealmSwift

/// A single to-do task, saved in the Realm database.
class Item: Object {
    @objc dynamic var title: String = ""
    @objc dynamic var done: Bool = false // shown as a checkmark in the list
    @objc dynamic var dateCreated: Date? // used to order search results
    
    // Inverse of Category.items: Realm works out which category holds this item,
    // so the link doesn't have to be stored a second time.
    var parentCategory = LinkingObjects(fromType: Category.self, property: "items")
}
