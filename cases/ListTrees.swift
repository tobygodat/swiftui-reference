import SwiftUI

struct Kind: Identifiable {
    let id: String
    var parts: [Kind]?
}

/// Rows that open and close: disclosure groups, outlines and sections.
struct ListTrees: View {
    @State private var page = 0
    @State private var open = false
    @State private var section = true
    private let kinds = [
        Kind(id: "Animals", parts: [Kind(id: "Birds", parts: [Kind(id: "Owl"), Kind(id: "Crow")]), Kind(id: "Fish")]),
        Kind(id: "Stones"), Kind(id: "Nothing", parts: [])]

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button("Next") { page += 1 }
                Button("Open by code") { open.toggle() }
                Button("Close section") { section.toggle() }
            }.frame(height: 40)
            switch page {
            case 0:
                List {
                    DisclosureGroup("Fruit") { leaf("Apple"); leaf("Pear") }
                    DisclosureGroup("Bound", isExpanded: $open) {
                        leaf("Inside")
                        DisclosureGroup("Deeper") { leaf("Deep") }
                    }
                    Text("After")
                }
            case 1:
                List(kinds, children: \.parts) { Text($0.id).onAppear { [id = $0.id] in print("~ appear \(id)") } }
            default:
                List {
                    Section("Shut", isExpanded: $section) { Text("in section"); Text("too") }
                    Section("Other") { Text("other") }
                }.listStyle(.sidebar)
            }
        }
        .onChange(of: open) { print("open \(open)") }
        .onChange(of: section) { print("section \(section)") }
    }

    func leaf(_ name: String) -> some View {
        Text(name).onAppear { print("~ appear \(name)") }.onDisappear { print("~ disappear \(name)") }
    }
}
