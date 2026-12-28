import SwiftUI

/// Where a search field stands in a tab, and a bar item without the shared background.
struct SearchTabs: View {
    @State private var text = ""
    @State private var page = 0

    var body: some View {
        switch page {
        case 0:
            TabView {
                Tab("Home", systemImage: "house") { screen("Home", placement: .automatic) }
                Tab("Other", systemImage: "gear") { Text("Other page") }
            }
        case 1:
            TabView {
                Tab("Home", systemImage: "house") { screen("Drawer", placement: .navigationBarDrawer(displayMode: .always)) }
                Tab("Other", systemImage: "gear") { Text("Other page") }
            }
        case 2:
            NavigationStack {
                Text("Middle").background(Color.yellow.frame(width: 2000, height: 2000)).toolbar {
                    ToolbarItem(placement: .topBarLeading) { Text("Bare").frame(width: 120, alignment: .leading) }.sharedBackgroundVisibility(.hidden)
                    ToolbarItem(placement: .topBarTrailing) { Button("Next") { page += 1 } }
                }
            }
        default:
            NavigationStack {
                Text("Middle").background(Color.yellow.frame(width: 2000, height: 2000)).toolbar {
                    ToolbarItem(placement: .topBarLeading) { Button("One") {} }
                    ToolbarItem(placement: .topBarLeading) { Button("Two") {} }.sharedBackgroundVisibility(.hidden)
                    ToolbarItem(placement: .topBarTrailing) { Text("Kept").frame(width: 120, alignment: .leading) }
                }
            }
        }
    }

    private func screen(_ title: String, placement: SearchFieldPlacement) -> some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 10) {
                    Button("Next") { page += 1 }
                    ForEach(0..<30) { row in Text("Row \(row)") }
                }
            }
            .navigationTitle(title)
            .searchable(text: $text, placement: placement, prompt: Text("Find a row"))
        }
    }
}
