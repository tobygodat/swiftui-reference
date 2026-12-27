import SwiftUI

struct Barred: View {
    let name: String
    var body: some View {
        VStack { Text("Body \(name)") }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { Button("Edit \(name)") {} }
                ToolbarItem(placement: .bottomBar) { Button("Below \(name)") {} }
            }
    }
}

struct ToolbarAlone: View {
    @State private var page = 0

    var body: some View {
        switch page {
        case 0:
            VStack {
                Button("Next") { page += 1 }
                Barred(name: "plain")
            }
        case 1:
            TabView {
                VStack {
                    Button("Next") { page += 1 }
                    Barred(name: "tab")
                }
                .tabItem { Text("One") }
                Text("Other").tabItem { Text("Two") }
            }
        default:
            NavigationStack {
                Barred(name: "stack")
            }
        }
    }
}
