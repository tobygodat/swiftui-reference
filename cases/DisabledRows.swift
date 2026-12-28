import SwiftUI

/// Rows of a list and tool bar buttons that are off, next to the same ones that are on.
struct DisabledRows: View {
    @State private var size = 1
    @State private var count = 1
    @State private var dark = false
    private let site = URL(string: "https://example.com")!

    @ViewBuilder private func lines(_ end: String) -> some View {
        NavigationLink("Next \(end)") { Text("There") }
        Link("Site \(end)", destination: site)
        Picker("Pick \(end)", selection: $size) { Text("Small").tag(1); Text("Large").tag(2) }
        Stepper("Step \(end)", value: $count)
        Button("Plain \(end)") {}.buttonStyle(.plain)
    }

    var body: some View {
        NavigationStack {
            List {
                Section { lines("on") }
                Section { lines("off") }.disabled(true)
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("Bar on") {} }
                ToolbarItem(placement: .principal) { Button("Night") { dark = true } }
                ToolbarItem(placement: .topBarTrailing) { Button("Bar off") {}.disabled(true) }
            }
        }
        .preferredColorScheme(dark ? .dark : .light)
    }
}
