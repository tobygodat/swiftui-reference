import SwiftUI

struct Size: View {
    let name: String
    @Environment(\.dynamicTypeSize) private var size
    var body: some View { Text(verbatim: "\(name) \(size)").font(.system(size: 10)) }
}

/// Limits on the text size, and controls, rows and bars at the default and at large sizes.
struct TypeLimits: View {
    @State private var at = 0
    @State private var on = true
    @State private var name = ""
    @State private var steps = 1
    private let sizes: [DynamicTypeSize] = [.large, .xSmall, .xxxLarge, .accessibility1, .accessibility5]

    var body: some View {
        VStack(spacing: 0) {
            Button("Next") { at = (at + 1) % sizes.count }.dynamicTypeSize(.large)
            VStack(spacing: 0) {
                Size(name: "plain")
                Size(name: "at most xLarge").dynamicTypeSize(...DynamicTypeSize.xLarge)
                Size(name: "at least xLarge").dynamicTypeSize(DynamicTypeSize.xLarge...)
                Size(name: "between").dynamicTypeSize(.medium ... .accessibility1)
                Size(name: "fixed").dynamicTypeSize(.small)
                Size(name: "inner loses").dynamicTypeSize(.small).dynamicTypeSize(...DynamicTypeSize.xLarge)
            }
            .dynamicTypeSize(sizes[at])
            NavigationStack {
                List {
                    Text("Row")
                    Label("Label", systemImage: "star")
                    Toggle("Toggle", isOn: $on)
                    Button("Button") {}
                    TextField("Field", text: $name)
                    LabeledContent("Left", value: "Right")
                    Stepper("Stepper", value: $steps)
                    Button("Bordered") {}.buttonStyle(.bordered)
                    Section("Header") { NavigationLink("Link") { Text("next") } }
                }
                .navigationTitle("Title")
            }
            .dynamicTypeSize(sizes[at])
        }
    }
}
