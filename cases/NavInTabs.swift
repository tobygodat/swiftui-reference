import SwiftUI

struct Leaf: View {
    let number: Int
    @State private var count = 0
    var body: some View {
        VStack { Text("Leaf \(number) count \(count)"); Button("Add") { count += 1 } }
            .navigationTitle("Leaf \(number)")
            .onAppear { print("appear leaf \(number)") }
            .onDisappear { print("disappear leaf \(number)") }
    }
}

struct Stack: View {
    let name: String
    @State private var path: [Int] = []
    var body: some View {
        NavigationStack(path: $path) {
            VStack { Text("\(name) root"); Button("Go 1") { path = [1] } }
                .navigationTitle(name)
                .navigationDestination(for: Int.self) { Leaf(number: $0) }
                .onAppear { print("appear \(name) root") }
                .onDisappear { print("disappear \(name) root") }
        }
        .onAppear { print("appear \(name) stack") }
        .onDisappear { print("disappear \(name) stack") }
    }
}

/// Whether a stack keeps its path behind another tab, and in a sheet that is shown twice.
struct NavInTabs: View {
    @State private var sheet = false
    var body: some View {
        TabView {
            Tab("One", systemImage: "star") {
                VStack { Button("Sheet") { sheet = true }; Stack(name: "First") }
            }
            Tab("Two", systemImage: "circle") { Text("Second") }
        }
        .sheet(isPresented: $sheet) { VStack { Button("Close") { sheet = false }; Stack(name: "Inner") } }
    }
}
