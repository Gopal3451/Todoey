//
//  CategoryViewController.swift
//  Todoey
//
//  Created by Gopal Kumar on 22/12/26.
//  Copyright © 2026 App Brewery. All rights reserved.
//

import UIKit
import RealmSwift
import ChameleonFramework

/// The home screen: lists all categories, each in its own colour.
/// Tapping a category opens its to-do items.
/// Swipe-to-delete is inherited from SwipeTableViewController.
class CategoryViewController: SwipeTableViewController {
    
    let realm = try! Realm()
    
    // Results is a live Realm collection: it reflects additions and deletions automatically,
    // so we only need to reload the table, not fetch the data again.
    var categories: Results<Category>?

    override func viewDidLoad() {
        super.viewDidLoad()
        
        loadCategories()
        tableView.separatorStyle = .none
    }
    
    // Applied every time the screen appears, because the items screen changes the
    // navigation bar's button colour and we need to restore it on the way back.
    override func viewWillAppear(_ animated: Bool) {
        // Calling super also clears the highlight on the previously tapped row.
        super.viewWillAppear(animated)
        
        if let blue = UIColor(hexString: "1D9BF6") {
                applyNavBarColour(blue, textColour: .white)
        }
    }
    
    //MARK: - TableView DataSource Methods
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return categories?.count ?? 1
    }
    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        // The superclass creates the swipeable cell; here we only fill it in.
        let cell = super.tableView(tableView, cellForRowAt: indexPath)
        
        if let category = categories?[indexPath.row] {
            cell.textLabel?.text = category.name
            
            // The colour is stored as a hex string, so convert it back to a UIColor.
            guard let categoryColour = UIColor(hexString: category.colour) else { fatalError() }
            cell.backgroundColor = categoryColour
            // Chameleon picks light or dark text so it stays readable on any background.
            cell.textLabel?.textColor = ContrastColorOf(categoryColour, returnFlat: true)
        }
        
        return cell
    }
    
    //MARK: - TableView Delegate Methods
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        performSegue(withIdentifier: "goToItems", sender: self)
    }
    
    // Passes the tapped category to the items screen before it is shown.
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        let destinationVC = segue.destination as! TodoListViewController
        if let indexPath = tableView.indexPathForSelectedRow {
            destinationVC.selectedCategory = categories?[indexPath.row]
        }
    }
    
    //MARK: - Data Manipulation Methods
    func save(category: Category) {
        do {
            try realm.write {
                realm.add(category)
            }
        } catch {
            print("Error saving category, \(error)")
        }
        
        tableView.reloadData()
    }
    
    func loadCategories() {
        categories = realm.objects(Category.self)
        
        tableView.reloadData()
    }
    
    //MARK: - Delete data from Swipe
    // Called by the superclass on swipe-to-delete. No reload is needed here,
    // because the swipe animation removes the row itself.
    override func updateModel(at indexPath: IndexPath) {
        if let categoryForDeletion = categories?[indexPath.row] {
            do {
                try self.realm.write {
                    self.realm.delete(categoryForDeletion)
                }
            } catch {
                print("Error deleting category, \(error)")
            }
        }
    }
    
    //MARK: - Add New Categories
    @IBAction func addButtonPressed(_ sender: UIBarButtonItem) {
        var textField = UITextField()
        let alert = UIAlertController(title: "Add new category", message: "", preferredStyle: .alert)
        
        let action = UIAlertAction(title: "Add category", style: .default) { action in
            
            // Safety check: never save a name that is empty or only spaces.
            guard let name = textField.text, !name.trimmingCharacters(in: .whitespaces).isEmpty else { return }
            
            let newCategory = Category()
            newCategory.name = name
            // A random colour is chosen once and saved, so it stays the same across launches.
            newCategory.colour = UIColor.randomFlat().hexValue()
            self.save(category: newCategory)
        }
        
        // The button starts disabled and is enabled only once real text is typed.
        action.isEnabled = false
        
        alert.addTextField { alertTextField in
            alertTextField.placeholder = "Create new category"
            alertTextField.addAction(UIAction { [weak alertTextField] _ in // weak avoids a retain cycle
                    let text = alertTextField?.text ?? ""
                    action.isEnabled = !text.trimmingCharacters(in: .whitespaces).isEmpty
        }, for: .editingChanged)
            textField = alertTextField
        }
        
        alert.addAction(action)
        present(alert, animated: true, completion: nil)
    }
}
