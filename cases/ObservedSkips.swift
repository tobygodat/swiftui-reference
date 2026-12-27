import Combine
import Observation
import SwiftUI

// Observed objects and @Observable models: unread properties, bindings to them, rows, and pushed screens.

final class Store: ObservableObject {
    @Published var name = "start"
    @Published var unread = 0
    var plain = 0
}
@Observable final class Row: Identifiable {
    let id: Int
    var count = 0
    init(_ id: Int) { self.id = id }
}

struct Holds: View {
    @StateObject private var store = Store()
    var body: some View {
        let _ = print("Holds.body")
        NamePart(name: $store.name)
        Text("Plain \(store.plain)")
        Button("Unread") { store.unread += 1 }
        Button("Plain only") { store.plain += 1 }
    }
}
struct NamePart: View {
    @Binding var name: String
    var body: some View { let _ = print("NamePart.body"); TextField("Name", text: $name) }
}
struct RowView: View {
    let row: Row
    var body: some View { let _ = print("RowView.\(row.id).body"); Button("Row \(row.id): \(row.count)") { row.count += 1 } }
}
struct Detail: View {
    let row: Row
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        let _ = print("Detail.body")
        Text("Detail \(row.count)")
        Button("Add in detail") { row.count += 1 }
        Button("Close") { dismiss() }
    }
}

struct ObservedSkips: View {
    @State private var rows = [Row(1), Row(2), Row(3)]
    @State private var unrelated = 0
    var body: some View {
        let _ = print("ObservedSkips.body")
        NavigationStack {
            VStack {
                Holds()
                ForEach(rows) { RowView(row: $0) }
                ForEach(rows) { row in Text("Inline \(row.id): \(row.count)") }
                Button("Reverse") { rows.reverse() }
                Button("Unrelated \(unrelated)") { unrelated += 1 }
                NavigationLink("Open") { Detail(row: rows[0]) }
            }
        }
    }
}
