import SwiftUI
struct Item: Identifiable { let id: Int }

struct Page: View {
    let id: Int
    @Binding var item: Item?
    @State private var count = 0
    @State private var nested = false
    var body: some View {
        VStack {
            Text("Item \(id) count \(count)")
            Button("Add") { count += 1 }
            Button("To 2") { item = Item(id: 2) }
            Button("None") { item = nil }
            Button("Nested") { nested = true }
        }
        .sheet(isPresented: $nested, onDismiss: { print("nested dismissed") }) {
            VStack { Text("Nested in \(id)"); Button("Close nested") { nested = false } }.onAppear { print("nested appear") }
        }
        .onAppear { print("appear \(id)") }
        .onDisappear { print("disappear \(id)") }
    }
}

struct SheetItem: View {
    @State private var item: Item?
    @State private var a = false
    @State private var b = false
    var body: some View {
        VStack {
            Text("Root \(item.map { "\($0.id)" } ?? "nil")")
            Button("Open 1") { item = Item(id: 1) }
            Button("Both") { a = true; b = true }
                .sheet(isPresented: $a) { Text("Sheet a \(b)") }
            Text("anchor").sheet(isPresented: $b) { Text("Sheet b \(a)") }
        }
        .sheet(item: $item, onDismiss: { print("onDismiss \(item == nil)") }) { Page(id: $0.id, item: $item) }
    }
}
