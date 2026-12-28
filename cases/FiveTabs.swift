import SwiftUI

/// Five tabs with a long name in the fourth place: where the selection is drawn and what it covers, and a button at the bottom of a page.
struct FiveTabs: View {
    @State private var tab = 1

    var body: some View {
        TabView(selection: $tab) {
            page("filled") { Text("Bottom").frame(maxWidth: .infinity).frame(height: 55).background(Color.green) }
                .tabItem { Label("One", systemImage: "house") }.tag(1)
            page("shaped") { Text("Bottom").frame(maxWidth: .infinity).frame(height: 55).background(Color.green, in: Rectangle()) }
                .tabItem { Label("Two", systemImage: "star") }.tag(2)
            Text("third").tabItem { Label("Three", systemImage: "heart") }.tag(3)
            Text("fourth").tabItem { Label("Shipping List", systemImage: "cart") }.tag(4)
            Text("fifth").tabItem { Label("More", systemImage: "ellipsis") }.tag(5)
        }
    }

    private func page(_ name: String, @ViewBuilder label: () -> some View) -> some View {
        VStack(spacing: 0) {
            Text(name)
            Spacer()
            Button(action: { print(name) }, label: label).buttonStyle(.plain)
        }
    }
}
