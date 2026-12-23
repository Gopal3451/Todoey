//
//  SwipeTableViewController.swift
//  Todoey
//
//  Created by Gopal Kumar on 22/12/26.
//  Copyright © 2026 App Brewery. All rights reserved.
//

import UIKit
import SwipeCellKit

/// Base class for both screens, so shared behaviour is written only once:
/// swipeable cells, swipe-to-delete and the white area below the list.
/// Subclasses fill in the cells and override updateModel(at:) to delete their own data.
class SwipeTableViewController: UITableViewController, SwipeTableViewCellDelegate {
    
    var cell: UITableViewCell?
    
    override func viewDidLoad() {
        super.viewDidLoad()

        tableView.rowHeight = 80.0
    }
    
    // The table's background is coloured (see applyNavBarColour below), so this view
    // covers everything under the last row to keep that area plain.
    let whiteArea = UIView()
    
    // Repositioned on every layout pass, so it follows the last row.
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        whiteArea.backgroundColor = .systemBackground // white in light mode, black in dark mode
        whiteArea.layer.zPosition = -1 // always behind the rows
        let rows = tableView.numberOfRows(inSection: 0)
        let bottom = rows > 0 ? tableView.rectForRow(at: IndexPath(row: rows - 1, section: 0)).maxY : tableView.contentSize.height
        whiteArea.frame = CGRect(x: 0, y: bottom, width: tableView.bounds.width, height: tableView.bounds.height)
        tableView.addSubview(whiteArea)
    }
    
    //MARK: - TableView Datasource Methods
    // Creates the swipeable cell; subclasses call super and then add their content.
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! SwipeTableViewCell
        cell.delegate = self
        return cell
    }

    //MARK: - Swipe Actions (SwipeCellKit)
    func tableView(_ tableView: UITableView, editActionsForRowAt indexPath: IndexPath, for orientation: SwipeActionsOrientation) -> [SwipeAction]? {
        // Only swiping from the right edge shows Delete.
        guard orientation == .right else { return nil }

        let deleteAction = SwipeAction(style: .destructive, title: "Delete") { action, indexPath in
            
            self.updateModel(at: indexPath)
            
        }

        // customize the action appearance
        deleteAction.image = UIImage(named: "delete-icon")

        return [deleteAction]
    }
    
    // A full swipe deletes the row without needing to tap the button.
    func tableView(_ tableView: UITableView, editActionsOptionsForRowAt indexPath: IndexPath, for orientation: SwipeActionsOrientation) -> SwipeOptions {
        var options = SwipeOptions()
        options.expansionStyle = .destructive
        return options
    }
    
    // Intentionally empty: each subclass overrides this to delete from Realm.
    func updateModel(at indexPath: IndexPath) {
        
    }
    
}

//MARK: - Navigation Bar Theme
extension UITableViewController {
    /// Gives a screen its own navigation bar colour and title colour.
    ///
    /// The bar is made transparent and the table behind it is coloured instead.
    /// Reason: during testing on iOS 27, a background colour set on the bar
    /// left the large title hidden.
    func applyNavBarColour(_ colour: UIColor, textColour: UIColor) {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.titleTextAttributes = [.foregroundColor: textColour]
        appearance.largeTitleTextAttributes = [.foregroundColor: textColour]
        navigationItem.largeTitleDisplayMode = .always
        // Set on navigationItem, so each screen keeps its own appearance.
        navigationItem.standardAppearance = appearance
        navigationItem.scrollEdgeAppearance = appearance
        navigationItem.compactAppearance = appearance
        // The bar itself is shared, so the button colour is set again by every screen.
        navigationController?.navigationBar.tintColor = textColour
        
        tableView.backgroundColor = colour
        
       
    }
}
