//
//  Category.swift
//  Todoey
//
//  Created by Gopal Kumar on 22/12/26.
//  Copyright © 2026 App Brewery. All rights reserved.
//

import Foundation
import RealmSwift

/// A group of to-do items (e.g. Home, Work), saved in the Realm database.
class Category: Object {
    // @objc dynamic lets Realm read and update these stored values.
    @objc dynamic var name: String = ""
    @objc dynamic var colour: String = "" // hex string such as "#5E4534"
    
    // One-to-many relationship: one category holds many items.
    let items = List<Item>()
    
}
