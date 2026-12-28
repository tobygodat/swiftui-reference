import SwiftUI

/// The text color of links, a button and plain text in a list before, during and after editing.
struct EditInks: View {
    @State private var names = ["Ada"]
    @State private var dark = false

    var body: some View {
        NavigationStack {
            List {
                NavigationLink("Page") { Text("page") }
                NavigationLink("Value", value: "value")
                NavigationLink("Off") { Text("off") }.disabled(true)
                Button("Button") {}
                Text("Words")
                ForEach(names, id: \.self) { name in NavigationLink(name) { Text(name) } }
                    .onDelete { names.remove(atOffsets: $0) }
            }
            .navigationDestination(for: String.self) { Text($0) }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("Night") { dark = true } }
                ToolbarItem(placement: .topBarTrailing) { EditButton() }
            }
        }
        .preferredColorScheme(dark ? .dark : .light)
    }
}
