import SwiftUI

struct Counter: View {
    let name: String
    @State private var count = 0
    var body: some View {
        VStack { Text("\(name) count \(count)"); Button("Add") { count += 1 } }
            .onAppear { print("appear \(name)") }
            .onDisappear { print("disappear \(name)") }
    }
}

/// A split view on a phone, where the columns become one stack.
struct NavSplit: View {
    @State private var page = 0
    @State private var item: Int?
    @State private var group: Int?
    @State private var leaf: String?
    @State private var column = NavigationSplitViewColumn.detail

    var body: some View {
        VStack(spacing: 0) {
            Text(verbatim: "item \(item ?? 0) group \(group ?? 0) leaf \(leaf ?? "none") column \(column == .detail ? "detail" : column == .sidebar ? "sidebar" : "content")")
            HStack {
                Button("Next") { page += 1 }
                Button("Set 2") { item = 2 }
                Button("Set 3") { item = 3 }
                Button("Clear") { item = nil }
            }
            HStack {
                Button("Show list") { column = .sidebar }
                Button("Show detail") { column = .detail }
            }
            switch page {
            case 0:
                NavigationSplitView {
                    List(1..<4, id: \.self, selection: $item) { Text("item \($0)") }.navigationTitle("Items")
                } detail: {
                    if let item { Counter(name: "Item \(item)").navigationTitle("Item \(item)") } else { Counter(name: "Nothing") }
                }
            case 1:
                NavigationSplitView {
                    List(1..<3, id: \.self, selection: $group) { Text("group \($0)") }.navigationTitle("Groups")
                } content: {
                    List(["\(group ?? 0).1", "\(group ?? 0).2"], id: \.self, selection: $leaf) { Text("leaf \($0)") }.navigationTitle("Leaves")
                } detail: {
                    Counter(name: "Leaf \(leaf ?? "none")").navigationTitle("Leaf")
                }
            default:
                NavigationSplitView(preferredCompactColumn: $column) {
                    Counter(name: "Side").navigationTitle("Side")
                } detail: {
                    Counter(name: "Main").navigationTitle("Main")
                }
            }
        }
        .onChange(of: item) { print("item \($0 ?? 0) to \($1 ?? 0)") }
        .onChange(of: group) { print("group \($0 ?? 0) to \($1 ?? 0)") }
        .onChange(of: leaf) { print("leaf \($0 ?? "none") to \($1 ?? "none")") }
    }
}
