import SwiftUI

struct Item: Identifiable {
    let id: Int?
    let name: String
}

struct Row: View {
    let item: Item
    @State private var count = 0
    init(_ item: Item) { self.item = item }
    var body: some View {
        HStack {
            Text(item.name)
            Button("\(item.name) \(count)") { count += 1; print("tapped \(item.name)") }.buttonStyle(.borderless)
        }
        .onAppear { print("appear \(item.name)") }
        .onDisappear { print("disappear \(item.name)") }
    }
}

/// A ForEach where several items have the same id, nil or 3.
struct RepeatedIDs: View {
    @State private var kind = "none"
    @State private var items = [Item(id: nil, name: "Salt"), Item(id: nil, name: "Oil"), Item(id: 3, name: "Rice"),
                                Item(id: nil, name: "Egg"), Item(id: 3, name: "Peas")]
    var body: some View {
        VStack {
            HStack { ForEach(["Column", "List", "Lazy"], id: \.self) { name in Button(name) { kind = name } } }
            Button("Remove first") { items.removeFirst() }
            switch kind {
            case "Column": VStack { ForEach(items) { Row($0) } }
            case "List": List { ForEach(items) { Row($0) } }
            case "Lazy": ScrollView { LazyVStack { ForEach(items) { Row($0) } } }
            default: Text("Pick one")
            }
        }
    }
}
