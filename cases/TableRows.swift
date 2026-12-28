import SwiftUI

struct Person: Identifiable {
    let id: Int
    let name: String, city: String, age: Int
}

struct NameCell: View {
    let name: String
    @Environment(\.horizontalSizeClass) private var size
    var body: some View {
        let _ = print("~\(name) is \(size == .compact ? "compact" : size == .regular ? "regular" : "nil")")
        Text(name)
    }
}

/// Which columns and headers of a table an iPhone shows, and what a tap on a row does.
struct TableRows: View {
    @State private var people = [Person(id: 1, name: "Ada", city: "Paris", age: 30), Person(id: 2, name: "Bob", city: "Rome", age: 20), Person(id: 3, name: "Cleo", city: "Oslo", age: 40)]
    @State private var chosen: Int?
    @State private var order = [KeyPathComparator(\Person.name)]

    var body: some View {
        VStack(spacing: 0) {
            Text("Chosen \(chosen.map { "\($0)" } ?? "none")")
            Button("By age") { order = [KeyPathComparator(\Person.age)] }
            Table(people, selection: $chosen, sortOrder: $order) {
                TableColumn("Name", value: \.name) { NameCell(name: $0.name) }
                TableColumn("City", value: \.city)
                TableColumn("Age", value: \.age) { Text("\($0.age) years") }
            }
        }
        .onChange(of: chosen) { print("chosen \($0.map { "\($0)" } ?? "none") to \($1.map { "\($0)" } ?? "none")") }
        .onChange(of: order.map(\.keyPath)) { print("order changed"); people.sort(using: order) }
    }
}
