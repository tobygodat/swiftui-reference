import SwiftUI

struct Branch: Identifiable {
    let id: String
    var parts: [Branch]?
}

/// How far iOS moves the views inside a disclosure group, by the frames of the texts themselves. The accessibility tree has only whole rows.
struct ListIndents: View {
    @State private var page = 0
    @State private var open = true
    private let branches = [
        Branch(id: "Tree", parts: [Branch(id: "Limb", parts: [Branch(id: "Twig", parts: [Branch(id: "Leaf")])]), Branch(id: "Bark")]),
        Branch(id: "Rock"), Branch(id: "Empty", parts: [])]

    var body: some View {
        VStack(spacing: 0) {
            Button("Next") { page += 1 }.frame(height: 40)
            switch page {
            case 0: List { groups }
            case 1: List { groups }.listStyle(.plain)
            case 2: List { groups }.listStyle(.sidebar)
            case 3: Form { groups }
            case 4: List(branches, children: \.parts) { Mark($0.id) }
            case 5: List(branches, children: \.parts) { Mark($0.id) }.listStyle(.sidebar)
            case 6: List { Section("Shut", isExpanded: $open) { Mark("in section") } }.listStyle(.sidebar)
            case 7: List { DisclosureGroup(isExpanded: $open) { Mark("inset").listRowInsets(EdgeInsets(top: 0, leading: 40, bottom: 0, trailing: 40)) } label: { Mark("label") } }
            default: VStack { groups }
            }
        }
    }

    @ViewBuilder var groups: some View {
        DisclosureGroup(isExpanded: $open) {
            Mark("one")
            Wide("wide one")
            DisclosureGroup(isExpanded: $open) {
                Mark("two")
                Wide("wide two")
                DisclosureGroup(isExpanded: $open) { Mark("three") } label: { Mark("label three") }
            } label: { Mark("label two") }
        } label: { Mark("label one") }
        Mark("after")
        Wide("wide after")
    }
}

/// A text that prints its own frame.
struct Mark: View {
    let name: String
    init(_ name: String) { self.name = name }
    var body: some View { Text(name).background(Frame(name)) }
}

/// A view as wide as its row allows, which shows the trailing side too.
struct Wide: View {
    let name: String
    init(_ name: String) { self.name = name }
    var body: some View { Color.gray.frame(height: 20).background(Frame(name)) }
}

struct Frame: View {
    let name: String
    init(_ name: String) { self.name = name }
    var body: some View {
        Color.clear.onGeometryChange(for: String.self) { proxy in
            let box = proxy.frame(in: .global)
            return [box.minX, box.minY, box.width, box.height].map { String(format: "%.2f", $0) }.joined(separator: " ")
        } action: { print("~\(name): \($0)") }
    }
}
