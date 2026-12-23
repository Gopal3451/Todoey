//
//  ViewController.swift
//  Todoey
//
//  Created by Philipp Muellauer on 02/12/2019.
//  Copyright © 2019 App Brewery. All rights reserved.
//

import UIKit
import RealmSwift
import ChameleonFramework

/// The items screen: shows the to-do items of one category.
/// Supports adding, searching, ticking off and swipe-to-delete.
/// The screen takes its theme colour from the selected category.
class TodoListViewController: SwipeTableViewController {
    
    var toDoItems: Results<Item>?
    let realm = try! Realm()
    
    // Set by CategoryViewController during the segue; items load as soon as it arrives.
    var selectedCategory: Category? {
        didSet{
            loadItems()
        }
    }
    @IBOutlet weak var searchBar: UISearchBar!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.separatorStyle = .none
    }
    
    // Theming is done here rather than in viewDidLoad, because by now the screen
    // is inside the navigation controller.
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let colourHex = selectedCategory?.colour {
            
            title = selectedCategory!.name
            
            if let navBarColour = UIColor(hexString: colourHex) {
                // Shared helper, defined in SwipeTableViewController.swift
                applyNavBarColour(navBarColour, textColour: ContrastColorOf(navBarColour, returnFlat: true))
                searchBar.barTintColor = navBarColour
                navigationItem.rightBarButtonItem?.tintColor = .white
            }
            
            
        }
    }
    
    //MARK: - TableView Datasource Methiods
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return toDoItems?.count ?? 1
    }
    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = super.tableView(tableView, cellForRowAt: indexPath)
        
        if let item = toDoItems?[indexPath.row] {
            cell.textLabel?.text = item.title
            
            // Gradient effect: each row is a little darker than the one above it.
            if let colour = UIColor(hexString: selectedCategory!.colour) {
                let fraction = CGFloat(indexPath.row) / CGFloat(toDoItems!.count)
                let shade = shaded(colour, by: fraction)
                cell.backgroundColor = shade
                cell.textLabel?.textColor = ContrastColorOf(shade, returnFlat: true)
            }
            
            cell.accessoryType = item.done ? .checkmark : .none
        } else {
            cell.textLabel?.text = "No Items Added"
        }
        
        return cell
    }
    
    // Lowers brightness by a share of itself, so rows never turn fully black
    // (Used instead of Chameleon's darken, which subtracts a fixed amount and
    // turned darker colours pure black after only a few rows.)
    func shaded(_ colour: UIColor, by fraction: CGFloat) -> UIColor {
        var h: CGFloat = 0, s: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        colour.getHue(&h, saturation: &s, brightness: &b, alpha: &a)
        return UIColor(hue: h, saturation: s, brightness: b * (1 - 0.95 * fraction), alpha: a)
    }
    
    //MARK: - TableView Delegate Methods
    // Tapping a row toggles its done state (checkmark).
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if let item = toDoItems?[indexPath.row] {
            do {
                // Realm objects can only be changed inside a write transaction.
                try realm.write {
                    item.done = !item.done
                }
            } catch {
                print("Error saving done status, \(error)")
            }
        }
        
        tableView.reloadData()
        tableView.deselectRow(at: indexPath, animated: true)
    }
    
    //MARK: - Data Manipulation Methods
    // Loads only this category's items, in alphabetical order.
    func loadItems() {
        
        toDoItems = selectedCategory?.items.sorted(byKeyPath: "title", ascending: true)
        
        tableView.reloadData()
    }
    
    override func updateModel(at indexPath: IndexPath) {
        if let item = toDoItems?[indexPath.row] {
            do {
                try realm.write {
                    realm.delete(item)
                }
            } catch {
                print("Error deleting item, \(error)")
            }
        }
    }
        
        //MARK: - Add New Items
        @IBAction func addButtonPressed(_ sender: UIBarButtonItem) {
            
            var textField = UITextField()
            
            let alert = UIAlertController(title: "Add new item", message: "", preferredStyle: .alert)
            
            let action = UIAlertAction(title: "Add Item", style: .default) { action in
                
                // Safety check: never save an empty or spaces-only title.
                guard let text = textField.text, !text.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                
                if let currentCategory = self.selectedCategory {
                    do {
                        try self.realm.write {
                            let newItem = Item()
                            newItem.title = text
                            newItem.dateCreated = Date()
                            // Appending to the category's list both links and saves the item.
                            currentCategory.items.append(newItem)
                        }
                    } catch {
                        print("Error saving new items, \(error)")
                    }
                    
                    
                }
                
                self.tableView.reloadData()
            }
            
            // The button starts disabled and is enabled only once real text is typed.
            action.isEnabled = false
            
            alert.addTextField { alertTextField in
                alertTextField.placeholder = "Create new item"
                alertTextField.addAction(UIAction { [weak alertTextField] _ in // weak avoids a retain cycle
                    let text = alertTextField?.text ?? ""
                    action.isEnabled = !text.trimmingCharacters(in: .whitespaces).isEmpty
                }, for: .editingChanged)
                    textField = alertTextField // Extending the scope of the textfield so that it can be used in action closure also to save
            }
            alert.addAction(action)
            
            present(alert, animated: true, completion: nil)
        }
        
        
    }

    
    //MARK: - SearchBar Delegate Methods
    extension TodoListViewController: UISearchBarDelegate {
        
        // Search ignores case and accents ([cd]); matches are ordered oldest first.
        func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
            toDoItems = toDoItems?.filter("title CONTAINS[cd] %@", searchBar.text!).sorted(byKeyPath: "dateCreated", ascending: true)
            tableView.reloadData()
        }
        
        // Clearing the search field brings back the full list.
        func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
            if searchBar.text?.count == 0 {
                loadItems() // Has default fetch request giving all items
                
                // Dismiss the keyboard on the main thread.
                DispatchQueue.main.async {
                    searchBar.resignFirstResponder()
                }
                
            }
        }
    }
