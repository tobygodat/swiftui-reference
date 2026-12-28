import SwiftUI
import UIKit

/// What UIKit's appearance proxies change in SwiftUI's own bars, lists and controls. A button sets one of them, and then
/// shows views that did not exist before.
struct Appearances: View {
    @State private var shown: String?
    private let red = UIColor(red: 1, green: 0, blue: 0, alpha: 1), green = UIColor(red: 0, green: 1, blue: 0, alpha: 1)
    private let blue = UIColor(red: 0, green: 0, blue: 1, alpha: 1)

    private func set(_ name: String) {
        let bar = UINavigationBar.appearance(), tabs = UITabBar.appearance()
        let look = UINavigationBarAppearance(), tabLook = UITabBarAppearance()
        look.configureWithOpaqueBackground()
        look.backgroundColor = blue
        look.titleTextAttributes = [.foregroundColor: red]
        look.largeTitleTextAttributes = [.foregroundColor: green]
        switch name {
        case "Both looks": (bar.standardAppearance, bar.scrollEdgeAppearance) = (look, look)
        case "Standard look": bar.standardAppearance = look
        case "Clear look":
            look.configureWithTransparentBackground()
            look.backgroundColor = blue
            (bar.standardAppearance, bar.scrollEdgeAppearance) = (look, look)
        case "Old names":
            (bar.barTintColor, bar.tintColor) = (blue, red)
            bar.titleTextAttributes = [.foregroundColor: red]
            bar.largeTitleTextAttributes = [.foregroundColor: green, .font: UIFont.systemFont(ofSize: 24)]
        case "Old background": bar.backgroundColor = blue
        case "Tab colors": (tabs.backgroundColor, tabs.unselectedItemTintColor, tabs.tintColor) = (blue, red, green)
        case "Tab look":
            tabLook.configureWithOpaqueBackground()
            tabLook.backgroundColor = blue
            tabLook.stackedLayoutAppearance.normal.iconColor = red
            tabLook.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: red]
            tabLook.stackedLayoutAppearance.selected.iconColor = green
            tabLook.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: green]
            (tabs.standardAppearance, tabs.scrollEdgeAppearance) = (tabLook, tabLook)
        case "Tables":
            let table = UITableView.appearance()
            (table.backgroundColor, table.separatorStyle, table.tintColor) = (red, .none, red)
            UITableViewCell.appearance().backgroundColor = blue
            UICollectionView.appearance().backgroundColor = green
            UISwitch.appearance().onTintColor = red
            UITextField.appearance().tintColor = red
        default: break
        }
        shown = name
    }

    var body: some View {
        if let shown {
            TabView {
                NavigationStack {
                    List {
                        Text(shown)
                        NavigationLink("Next") {
                            Text("Second page").navigationTitle("Small").navigationBarTitleDisplayMode(.inline)
                                .toolbar { Button("Item") { } }
                        }
                        Toggle("Switch", isOn: .constant(true))
                        ForEach(0..<30) { Text("Row \($0)") }
                    }
                    .navigationTitle("Large")
                }
                .tabItem { Label("Home", systemImage: "square.fill") }
                Text("Other").tabItem { Label("Rest", systemImage: "circle.fill") }
            }
        } else {
            VStack(spacing: 12) {
                ForEach(["Nothing", "Both looks", "Standard look", "Clear look", "Old names", "Old background", "Tab colors", "Tab look", "Tables"], id: \.self) { name in
                    Button(name) { set(name) }
                }
            }
        }
    }
}
