# Todoey ✅📱

A UIKit iOS to-do list app that organizes tasks into colour-coded categories. You can add, search, tick off and delete tasks, with everything saved on the device.

Built using **Swift**, **UIKit** and **Realm**, as a course project based on The App Brewery's Todoey starter project.

---

## 📸 Screenshots

<p>
  <img src="Screenshots/categories.png" width="250" alt="Category list">
  <img src="Screenshots/tasks.png" width="250" alt="Task list">
  <img src="Screenshots/search.png" width="250" alt="Search results">
</p>

---

## 🌟 Features

- **Categories**: Group tasks into categories, each with its own randomly chosen colour.
- **Tasks**: Add tasks to a category and tap to mark them as done.
- **Live Search**: The list filters as you type, showing tasks whose titles start with your text, ignoring case and accents.
- **Swipe to Delete**: Remove categories and tasks with a swipe.
- **Colour Theming**: Each task screen takes its category's colour, with a gradient down the list and readable text colours.
- **Input Validation**: The Add button stays disabled until real text is typed.
- **Local Persistence**: Data is stored offline using Realm.

---

## 🛠️ Tech Stack & Architecture

- **Language**: Swift
- **UI Framework**: UIKit with Storyboards
- **Architecture**: MVC (Model-View-Controller)
- **Data Persistence**: RealmSwift
- **Libraries**: SwipeCellKit, ChameleonFramework
- **Dependency Manager**: CocoaPods
- **Minimum iOS**: 17.6

---

## 🔧 What I Changed for Recent iOS Versions

- Rebuilt the navigation bar theming so large titles stay visible over category colours.
- Replaced the gradient calculation so dark colours don't turn pure black after a few rows.

---

## 🚀 Getting Started

1. Clone the repository.
2. Run `pod install` in the folder containing the `Podfile`.
3. Open `Todoey.xcworkspace` in Xcode.
4. Choose a simulator and run.

---

## 👤 Author

**Gopal Kumar**

## 🙏 Acknowledgements

Starter project and course material by [The App Brewery](https://www.appbrewery.co).
