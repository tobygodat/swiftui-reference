import SwiftUI

struct Box: View {
    let name: String
    init(_ name: String) { self.name = name }
    var body: some View { Color.gray.frame(height: 30).accessibilityElement().accessibilityLabel(name) }
}

/// Styles written as types, as older apps do, for lists, fields, buttons and progress views.
struct StyleTypes: View {
    @State private var page = 0
    @State private var text = "words"
    @State private var open = true
    var body: some View {
        VStack(spacing: 0) {
            Button("Next") { page += 1 }.frame(height: 40)
            switch page {
            case 0: List { rows }.listStyle(GroupedListStyle())
            case 1: List { rows }.listStyle(InsetGroupedListStyle())
            case 2: List { rows }.listStyle(InsetListStyle())
            case 3: List { rows }.listStyle(SidebarListStyle())
            case 4: List { rows }.listStyle(PlainListStyle())
            case 5:
                VStack {
                    TextField("Rounded", text: $text).textFieldStyle(RoundedBorderTextFieldStyle())
                    TextField("Plain", text: $text).textFieldStyle(PlainTextFieldStyle())
                    TextField("Default", text: $text).textFieldStyle(DefaultTextFieldStyle())
                    Button("Borderless") {}.buttonStyle(BorderlessButtonStyle())
                    Button("Bordered") {}.buttonStyle(BorderedButtonStyle())
                    Button("Prominent") {}.buttonStyle(BorderedProminentButtonStyle())
                    ProgressView("Turning").progressViewStyle(CircularProgressViewStyle(tint: .red))
                    ProgressView("Line", value: 0.5).progressViewStyle(LinearProgressViewStyle(tint: .red))
                }
            default:
                VStack(alignment: .leading) {
                    DisclosureGroup(isExpanded: $open) { Box("inside") } label: { Text("Labelled") }
                    DisclosureGroup(isExpanded: $open, content: { Box("second") }, label: { Label("With icon", systemImage: "star") })
                    DisclosureGroup("Titled", isExpanded: $open) { Box("third") }
                    Text("open \(open)")
                }
            }
        }
    }

    @ViewBuilder private var rows: some View {
        Section("Head") { Box("a"); Box("b") }
        Section { Box("c") } footer: { Text("Foot") }
    }
}
