import SwiftUI

struct Box: View {
    let name: String
    init(_ name: String) { self.name = name }
    var body: some View { Color.gray.accessibilityElement().accessibilityLabel(name) }
}

struct Child: View {
    let name: String
    var body: some View {
        switch name {
        case "auto": Box("auto box").navigationTitle("Auto")
        case "large": Box("large box").navigationTitle("Large").navigationBarTitleDisplayMode(.large)
        case "inline": Box("inline box").navigationTitle("Inline").navigationBarTitleDisplayMode(.inline)
        case "untitled": Box("untitled box")
        case "hidden back": Box("no back box").navigationTitle("No back").navigationBarBackButtonHidden(true)
        case "hidden bar": VStack { Box("no bar box"); Pop() }.navigationTitle("No bar").navigationBarHidden(true)
        case "toolbar hidden": VStack { Box("no toolbar box"); Pop() }.navigationTitle("No toolbar").toolbar(.hidden, for: .navigationBar)
        case "two": VStack { Box("one").navigationTitle("First"); Box("two").navigationTitle("Second") }.navigationTitle("Outer")
        case "two inner": VStack { Box("one").navigationTitle("First"); Box("two").navigationTitle("Second") }
        case "list": List(0..<3, id: \.self) { Text("row \($0)") }.navigationTitle("List")
        case "plain list": List(0..<3, id: \.self) { Text("row \($0)") }.listStyle(.plain).navigationTitle("Plain list").navigationBarTitleDisplayMode(.inline)
        default: ScrollView { Text("scrolled") }.navigationTitle("A title that is much too long for one line on this phone")
        }
    }
}

struct Pop: View {
    @Environment(\.dismiss) private var dismiss
    var body: some View { Button("Pop") { dismiss() } }
}

struct NavTitles: View {
    @State private var inline = false
    @State private var path: [String] = []
    let names = ["auto", "large", "inline", "untitled", "hidden back", "hidden bar", "toolbar hidden", "two", "two inner", "list", "plain list", "long"]

    var body: some View {
        VStack(spacing: 0) {
            NavigationStack(path: $path) {
                VStack(spacing: 0) {
                    ForEach(names, id: \.self) { NavigationLink($0, value: $0) }
                    Button("Mode") { inline.toggle() }
                    Box("root box")
                }
                .navigationTitle("Home")
                .navigationBarTitleDisplayMode(inline ? .inline : .automatic)
                .navigationDestination(for: String.self) { Child(name: $0) }
            }
            Button("Clear") { path = [] }.frame(height: 30)
        }
    }
}
