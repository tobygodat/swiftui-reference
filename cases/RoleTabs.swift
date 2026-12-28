import SwiftUI

/// Where the tab with the search role stands, what it shows of its label, and which tab a tap chooses.
struct RoleTabs: View {
    @State private var page = 0
    @State private var chosen = 1

    var body: some View {
        switch page {
        case 0:
            TabView(selection: $chosen) {
                Tab("One", systemImage: "star", value: 1) { screen("first") }
                Tab("Two", systemImage: "heart", value: 2) { screen("second") }
                Tab(value: 3, role: .search) { screen("search") }
            }
            .onChange(of: chosen) { print("chosen \(chosen)") }
        case 1:
            TabView {
                Tab("Find", systemImage: "camera.fill", role: .search) { screen("camera") }
                Tab("One", systemImage: "star") { screen("first") }
                Tab("Two", systemImage: "heart") { screen("second") }
                Tab("Three", systemImage: "bolt") { screen("third") }
                Tab("Four", systemImage: "gear") { screen("fourth") }
            }
        default:
            TabView {
                Tab("One", systemImage: "star") { screen("first") }
                Tab(role: .search) { NavigationStack { screen("search").navigationTitle("Look") } }
            }
        }
    }

    private func screen(_ name: String) -> some View {
        VStack { Text(name); Button("Next") { page += 1 } }.onAppear { print("appear \(name)") }
    }
}
