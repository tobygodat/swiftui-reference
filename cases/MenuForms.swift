import SwiftUI

struct MenuForms: View {
    @State private var last = "none"
    @State private var size = 1
    @State private var isOn = false

    var body: some View {
        VStack(spacing: 16) {
            Text("Last \(last)")
            Text("Size \(size), \(isOn ? "on" : "off")")
            Menu("Add") {
                Button("Note") { last = "note" }
                Button("Photo", systemImage: "photo") { last = "photo" }
                Divider()
                Button("Remove", role: .destructive) { last = "remove" }
                Button("Never") { last = "never" }.disabled(true)
            }
            Menu {
                Picker("Size", selection: $size) { Text("Small").tag(1); Text("Large").tag(2) }
                Toggle("Bold", isOn: $isOn)
                Section("More") { Button("Extra") { last = "extra" } }
                Menu("Inside") { Button("Deep") { last = "deep" } }
            } label: { Label("Options", systemImage: "gear") }
            Menu("Quick") { Button("Slow") { last = "slow" } } primaryAction: { last = "quick" }
            Menu("Off") { Button("Hidden") {} }.disabled(true)
        }
    }
}
