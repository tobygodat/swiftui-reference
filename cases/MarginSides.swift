import SwiftUI

struct Box: View {
    let name: String
    init(_ name: String) { self.name = name }
    var body: some View { Color.gray.frame(height: 30).accessibilityElement().accessibilityLabel(name) }
}

/// `contentMargins` on one side at a time: on lists, on a scroll view, and on scroll views inside the view that has the modifier.
struct MarginSides: View {
    @State private var page = 0

    var body: some View {
        VStack(spacing: 0) {
            Button("Next") { page += 1 }.frame(height: 40)
            switch page {
            case 0: List { rows() }
            case 1: List { rows() }.contentMargins(.leading, 60, for: .scrollContent)
            case 2: List { rows() }.contentMargins(.trailing, 60, for: .scrollContent)
            case 3: List { rows() }.contentMargins(.top, 0, for: .scrollContent)
            case 4: List { rows() }.contentMargins(.top, 70, for: .scrollContent)
            case 5: List { rows() }.listStyle(.plain)
            case 6: List { rows() }.listStyle(.plain).contentMargins(.leading, 60, for: .scrollContent)
            case 7: List { rows(20) }
            case 8: List { rows(20) }.contentMargins(.bottom, 100, for: .scrollContent)
            case 9: ScrollView { column }.contentMargins(.horizontal, 50, for: .scrollContent)
            case 10: ScrollView { column }.contentMargins(.leading, 50, for: .scrollContent)
            case 11: ScrollView { VStack { Text("Outer"); across("in") } }
            case 12: ScrollView { VStack { Text("Outer"); across("in") } }.contentMargins(.horizontal, 40, for: .scrollContent)
            default: VStack { across("upper"); ScrollView { column } }.contentMargins(.horizontal, 40, for: .scrollContent)
            }
        }
    }

    @ViewBuilder private func rows(_ count: Int = 1) -> some View {
        Section { Box("a"); Box("b") }
        Section("Head") { Box("c") }
        Section { ForEach(0..<count, id: \.self) { Box("d\($0)") } } footer: { Text("Foot") }
    }

    private var column: some View {
        VStack { Text("Words"); Box("wide") }.frame(maxWidth: .infinity)
    }

    private func across(_ name: String) -> some View {
        ScrollView(.horizontal) { HStack { ForEach(0..<6, id: \.self) { Box("\(name) \($0)").frame(width: 100) } } }
    }
}
