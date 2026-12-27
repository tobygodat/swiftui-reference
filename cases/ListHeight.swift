import SwiftUI

struct Box: View {
    let name: String
    init(_ name: String) { self.name = name }
    var body: some View { Color.gray.accessibilityElement().accessibilityLabel(name) }
}

struct ListHeight: View {
    @State private var count = 2
    @State private var plain = true

    var body: some View {
        VStack(spacing: 0) {
            Button("Two rows") { count = 2 }
            Button("Twenty rows") { count = 20 }
            Button("Change style") { plain.toggle() }
            Box("above").frame(height: 10)
            if plain {
                List(1...count, id: \.self) { Text("Row \($0)") }.listStyle(.plain).frame(height: 300)
            } else {
                List(1...count, id: \.self) { Text("Row \($0)") }.listStyle(.insetGrouped).frame(height: 300)
            }
            Box("below").frame(height: 10)
        }
    }
}
