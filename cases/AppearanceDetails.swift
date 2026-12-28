import SwiftUI
import UIKit

/// What UIKit's appearance proxies change in SwiftUI's own bars, lists and controls. A button sets one of them, and then
/// shows views that did not exist before.
struct AppearanceDetails: View {
    @State private var shown: String?
    private let red = UIColor(red: 1, green: 0, blue: 0, alpha: 1), green = UIColor(red: 0, green: 1, blue: 0, alpha: 1)
    private let blue = UIColor(red: 0, green: 0, blue: 1, alpha: 1)

    private func set(_ name: String) {
        let bar = UINavigationBar.appearance(), tabs = UITabBar.appearance()
        let look = UINavigationBarAppearance()
        look.configureWithOpaqueBackground()
        look.backgroundColor = blue
        look.titleTextAttributes = [.foregroundColor: red]
        look.largeTitleTextAttributes = [.foregroundColor: green]
        switch name {
        case "Tab tint": tabs.tintColor = green
        case "Tab others": tabs.unselectedItemTintColor = red
        case "Edge look": bar.scrollEdgeAppearance = look
        case "Opaque look":
            let plain = UINavigationBarAppearance()
            plain.configureWithOpaqueBackground()
            (bar.standardAppearance, bar.scrollEdgeAppearance) = (plain, plain)
        case "Solid bar": (bar.isTranslucent, bar.barTintColor) = (false, blue)
        case "Both kinds":
            look.titleTextAttributes = [:]
            look.largeTitleTextAttributes = [:]
            bar.titleTextAttributes = [.foregroundColor: red]
            bar.largeTitleTextAttributes = [.foregroundColor: green]
            look.backgroundColor = UIColor(red: 1, green: 1, blue: 0, alpha: 1)
            (bar.standardAppearance, bar.scrollEdgeAppearance) = (look, look)
        case "Tab fill": tabs.backgroundColor = blue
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
                ForEach(["Tab tint", "Tab others", "Edge look", "Opaque look", "Solid bar", "Both kinds", "Tab fill"], id: \.self) { name in
                    Button(name) { set(name) }
                }
            }
        }
    }
}
