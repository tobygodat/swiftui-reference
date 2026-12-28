import SwiftUI

/// More controls that are off, next to the same ones that are on. `DisabledStyles` has the button styles.
struct DisabledMore: View {
    @State private var isOn = true
    @State private var isOff = false
    @State private var size = 1
    @State private var part = 0.5
    @State private var count = 1
    @State private var dark = false
    @State private var rows = false
    private let site = URL(string: "https://example.com")!

    @ViewBuilder private func views(_ end: String) -> some View {
        Button("Bordered \(end)") {}.buttonStyle(.bordered)
        Button("Red \(end)") {}.buttonStyle(.bordered).tint(.red)
        Button("Filled \(end)") {}.buttonStyle(.borderedProminent)
        Button("Remove \(end)", role: .destructive) {}.buttonStyle(.bordered)
        Menu("Menu \(end)") { Button("Hidden") {} }
        Link("Link \(end)", destination: site)
        Button {} label: { Label("Icon \(end)", systemImage: "square.fill") }
        Button("Teal \(end)") {}.foregroundStyle(.teal)
        Button {} label: { Text("Faint \(end)").foregroundStyle(.secondary) }
        Picker("Pick \(end)", selection: $size) { Text("Small").tag(1); Text("Large").tag(2) }.pickerStyle(.menu)
        Slider(value: $part) { Text("Slide \(end)") }
        Stepper("Step \(end)", value: $count)
    }

    @ViewBuilder private func lines(_ end: String) -> some View {
        Button("Row \(end)") {}
        Button("Erase \(end)", role: .destructive) {}
        Button { } label: { Text("Black \(end)").foregroundStyle(Color.primary) }
        Toggle("Track \(end)", isOn: $isOn)
        Toggle("Rest \(end)", isOn: $isOff)
        Text("Words \(end)")
        NavigationLink("Next \(end)") { Text("There") }
    }

    var body: some View {
        if rows {
            NavigationStack {
                List {
                    Button("Night") { dark = true }
                    Section { lines("on") }
                    Section { lines("off") }.disabled(true)
                }
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) { Button("Bar on") {} }
                    ToolbarItem(placement: .topBarTrailing) { Button("Bar off") {}.disabled(true) }
                }
            }
            .preferredColorScheme(dark ? .dark : .light)
        } else {
            VStack(spacing: 4) {
                HStack { Button("Dark") { dark = true }; Button("Rows") { rows = true } }
                HStack(spacing: 10) {
                    VStack(spacing: 8) { views("on") }
                    VStack(spacing: 8) { views("off") }.disabled(true)
                }
            }
            .padding()
            .preferredColorScheme(dark ? .dark : .light)
        }
    }
}
