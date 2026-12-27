import SwiftUI
struct Page: View {
    let name: String
    @Binding var selection: String
    @State private var count = 0
    var body: some View {
        let _ = print("~body \(name)")
        VStack {
            Text("\(name) page \(count)")
            Button("Add \(name)") { count += 1 }
            Button("Go to third") { selection = "third" }
            Button("Go nowhere") { selection = "nowhere" }
        }
        .onAppear { print("appear \(name)") }
        .onDisappear { print("disappear \(name)") }
        .task { print("task \(name)") }
    }
}

struct Tabs: View {
    @State private var selection = "home"
    var body: some View {
        TabView(selection: $selection) {
            Page(name: "home", selection: $selection).tabItem { Label("Home", systemImage: "house") }.tag("home")
            Page(name: "search", selection: $selection).tabItem { Image(systemName: "star"); Text("Search") }.tag("search")
            Page(name: "third", selection: $selection).tabItem { Text("Third") }.tag("third")
        }
        .onChange(of: selection) { print("selection \(selection)") }
    }
}
