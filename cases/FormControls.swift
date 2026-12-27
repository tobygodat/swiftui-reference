import SwiftUI

struct FormControls: View {
    @State private var page = 0
    @State private var on = true
    @State private var name = ""
    @State private var choice = 1
    @State private var count = 2
    @State private var open = false

    var body: some View {
        NavigationStack {
            Form {
                Button("Next") { page += 1 }
                switch page {
                case 0:
                    Section("Fields") {
                        TextField("Name", text: $name)
                        Toggle("Alerts", isOn: $on)
                        LabeledContent("Version", value: "1.2")
                        LabeledContent("Custom") { Text("three") }
                        NavigationLink("More") { Text("More page") }
                        NavigationLink { Text("Two page") } label: { VStack(alignment: .leading) { Text("Top"); Text("under").font(.caption) } }
                        Stepper("Count \(count)", value: $count)
                    }
                case 1:
                    Section("Pickers") {
                        Picker("Menu", selection: $choice) { choices }
                        Picker("Link", selection: $choice) { choices }.pickerStyle(.navigationLink)
                        Picker("Segments", selection: $choice) { choices }.pickerStyle(.segmented)
                    }
                    Picker("Inline", selection: $choice) { choices }.pickerStyle(.inline)
                default:
                    DisclosureGroup("Group", isExpanded: $open) { Text("Inside"); Text("Second") }
                    Button("Toggle group") { open.toggle() }
                }
            }
            .navigationTitle("Controls")
        }
    }

    @ViewBuilder var choices: some View {
        Text("One").tag(1)
        Text("Two").tag(2)
    }
}
