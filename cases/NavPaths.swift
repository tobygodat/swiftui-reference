import SwiftUI

struct Leaf: View {
    let name: String
    @Environment(\.dismiss) private var dismiss
    @Environment(\.presentationMode) private var mode
    @Environment(\.isPresented) private var isPresented
    @State private var count = 0

    var body: some View {
        VStack {
            Text("\(name) count \(count)")
            Text("presented \(isPresented) \(mode.wrappedValue.isPresented)")
            Button("Add") { count += 1 }
            Button("Dismiss") { dismiss() }
            Button("Old dismiss") { mode.wrappedValue.dismiss() }
            NavigationLink("Int 7", value: 7)
            NavigationLink("Text b", value: "b")
            NavigationLink("Unknown", value: 1.5)
        }
        .navigationTitle(name)
        .onAppear { print("appear \(name)") }
        .onDisappear { print("disappear \(name)") }
    }
}

struct Thing: Identifiable, Hashable { let id: Int }

struct NavPaths: View {
    @State private var path = NavigationPath()
    @State private var thing: Thing?
    @State private var shown = false

    var body: some View {
        NavigationStack(path: $path) {
            List {
                Text("path \(path.count) \(path.isEmpty) thing \(thing?.id ?? 0) shown \(shown)")
                NavigationLink("Int 1", value: 1)
                NavigationLink(value: "a") { Label("Text a", systemImage: "star") }
                NavigationLink("Unknown", value: 1.5)
                NavigationLink("Nothing", value: Int?.none)
                NavigationLink("View") { Leaf(name: "View") }
                Button("Thing 1") { thing = Thing(id: 1) }
                Button("Shown") { shown = true }
                Button("Push two") { path.append(1); path.append("a") }
                Button("Coded") {
                    let data = path.codable.flatMap { try? JSONEncoder().encode($0) }
                    print("coded \(data.map { String(decoding: $0, as: UTF8.self) } ?? "nil")")
                }
            }
            .navigationTitle("Root")
            .navigationDestination(for: Int.self) { Leaf(name: "Int \($0)") }
            .navigationDestination(for: String.self) { Leaf(name: "Text \($0)") }
            .navigationDestination(item: $thing) { thing in
                VStack { Leaf(name: "Thing \(thing.id)"); Button("Thing 2") { self.thing = Thing(id: 2) } }
            }
            .navigationDestination(isPresented: $shown) { Leaf(name: "Shown") }
        }
        .onChange(of: path) { print("path \(path.count)") }
        .onChange(of: thing) { print("thing \(thing?.id ?? 0)") }
        .onChange(of: shown) { print("shown \(shown)") }
    }
}
