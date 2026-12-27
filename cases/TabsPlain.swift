import SwiftUI
struct Page: View {
    let number: Int
    @State private var count = 0
    var body: some View {
        VStack { Text("Page \(number) count \(count)"); Button("Add") { count += 1 } }
            .onAppear { print("appear \(number)") }.onDisappear { print("disappear \(number)") }
    }
}

struct TabsPlain: View {
    var body: some View {
        TabView {
            NavigationStack { Page(number: 1).navigationTitle("First") }.tabItem { Text("One") }
            Page(number: 2).tabItem { Text("Two") }
            Text("no item")
        }
    }
}
