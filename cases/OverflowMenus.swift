import SwiftUI

/// What the overflow menu of a tool bar and items for secondary actions look like, and how tabs that can be customized behave on an iPhone.
struct OverflowMenus: View {
    @State private var page = 0
    @State private var isOn = false
    @State private var customization = TabViewCustomization()

    var body: some View {
        switch page {
        case 0:
            NavigationStack {
                content.navigationTitle("Menu").toolbar {
                    ToolbarItem(placement: .topBarPinnedTrailing) { Button("Settings", systemImage: "gear") { print("settings") } }
                    ToolbarOverflowMenu {
                        Toggle("Show totals", isOn: $isOn)
                        Button("About") { print("about") }
                    }
                }
            }
        case 1:
            NavigationStack {
                content.navigationTitle("Secondary").toolbar {
                    ToolbarItem(placement: .primaryAction) { Button("Add", systemImage: "plus") { print("add") } }
                    ToolbarItem(placement: .secondaryAction) { Button("Sort", systemImage: "arrow.up.arrow.down") { print("sort") } }
                    ToolbarItem(placement: .secondaryAction) { Button("Delete", systemImage: "trash") { print("delete") } }
                }
            }
        case 2:
            NavigationStack {
                content.navigationTitle("Many").toolbar {
                    ToolbarItem(placement: .topBarTrailing) { Button("First long") {} }.visibilityPriority(.high)
                    ToolbarItem(placement: .topBarTrailing) { Button("Second long") {} }
                    ToolbarItem(placement: .topBarTrailing) { Button("Third long") {} }
                    ToolbarItem(placement: .topBarTrailing) { Button("Fourth long") {} }
                }
            }
        default:
            TabView {
                Tab("Home", systemImage: "house") { content }.customizationID("home")
                Tab("Other", systemImage: "gear") { Text("Other page") }.customizationID("other").defaultVisibility(.hidden, for: .tabBar)
            }
            .tabViewCustomization($customization)
        }
    }

    private var content: some View {
        VStack {
            Text("Totals \(isOn ? "on" : "off")")
            Button("Next") { page += 1 }
        }
    }
}
