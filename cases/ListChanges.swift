import SwiftUI

struct Item: Identifiable, Equatable {
    let id: String
    var name: String
}

struct ItemRow: View {
    let id: String
    @Binding var item: Item
    @State private var marked = false
    var body: some View {
        HStack {
            Text("\(item.name)\(marked ? " marked" : "")")
            TextField("name \(item.name)", text: $item.name)
            Button("Mark \(id)") { marked = true }.buttonStyle(.borderless)
        }
        .onAppear { print("~ appear \(id)") }
        .onDisappear { print("~ disappear \(id)") }
        .onChange(of: item) { print("~ change \($0.name) to \($1.name)") }
    }
}

/// What rows keep when the list's data is changed around them.
struct ListChanges: View {
    @State private var items = ["a", "b", "c"].map { Item(id: $0, name: $0) }

    var body: some View {
        VStack(spacing: 0) {
            Text(items.map(\.name).joined(separator: ","))
            HStack {
                Button("Insert") { items.insert(Item(id: "new", name: "new"), at: 1) }
                Button("Remove b") { items.removeAll { $0.id == "b" } }
                Button("Add b") { items.append(Item(id: "b", name: "b")) }
                Button("Shuffle") { items.reverse() }
            }
            HStack {
                Button("Rename c") { if let at = items.firstIndex(where: { $0.id == "c" }) { items[at].name = "c2" } }
                Button("Replace all") { items = ["x", "c"].map { Item(id: $0, name: $0) } }
                Button("Empty") { items = [] }
            }
            List($items, editActions: .all) { $item in ItemRow(id: item.id, item: $item) }.listStyle(.plain)
        }
    }
}
