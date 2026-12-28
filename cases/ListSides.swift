import SwiftUI

struct Box: View {
    let name: String
    init(_ name: String) { self.name = name }
    var body: some View { Color.gray.frame(height: 30).accessibilityElement().accessibilityLabel(name) }
}

/// The side margins of an inset grouped list that does not reach the edges of the screen.
struct ListSides: View {
    @State private var page = 0
    var body: some View {
        VStack(spacing: 0) {
            Button("Next") { page += 1 }.frame(height: 40)
            switch page {
            case 0: rows("")
            case 1: rows("").padding(.leading, 30)
            case 2: rows("").padding(.horizontal, 1)
            case 3: rows("").padding(.horizontal, 10)
            case 4: rows("").padding(.horizontal, 20)
            case 5: rows("").frame(width: 300)
            default: HStack(spacing: 0) { rows("left "); rows("right ") }
            }
        }
    }

    private func rows(_ name: String) -> some View {
        List {
            Section("\(name)Head") { Box("\(name)a"); Box("\(name)b") }
            Section { Box("\(name)c") } footer: { Text("\(name)Foot") }
        }
    }
}
