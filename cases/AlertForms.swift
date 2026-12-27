import SwiftUI
struct Item: Identifiable { let id: Int }

struct AlertForms: View {
    @State private var ask = false
    @State private var plain = false
    @State private var naming = false
    @State private var presenting = false
    @State private var number: Int?
    @State private var only = false
    @State private var old = false
    @State private var two = false
    @State private var item: Item?
    @State private var log = "none"
    var body: some View {
        VStack {
            Text("Log \(log)")
            Button("Ask") { ask = true }
                .alert("Really?", isPresented: $ask) {
                    Button("Delete", role: .destructive) { print("delete, ask \(ask)"); log = "deleted" }
                    Button("Keep") { log = "kept" }
                    Button("Cancel", role: .cancel) { print("cancel, ask \(ask)"); log = "cancelled" }
                } message: { Text("It cannot be undone.") }
            Button("Plain") { plain = true }.alert("Plain title", isPresented: $plain) {}
            Button("Naming") { naming = true }.alert(Text("Named"), isPresented: $naming) { Button("Save") { log = "saved" }; Button("Later") {} }
            Button("Presenting") { number = 7; presenting = true }
                .alert("Number", isPresented: $presenting, presenting: number) { n in Button("Use \(n)") { log = "used \(n)" } } message: { Text("Got \($0)") }
            Button("Only delete") { only = true }.alert("Only", isPresented: $only) { Button("Remove", role: .destructive) { log = "removed" } }
            Button("Old") { old = true }.alert(isPresented: $old) { Alert(title: Text("Old title"), message: Text("Old message"), dismissButton: .default(Text("Got it")) { print("got it, old \(old)") }) }
            Button("Old two") { two = true }.alert(isPresented: $two) {
                Alert(title: Text("Two"), primaryButton: .destructive(Text("Yes")) { log = "yes" }, secondaryButton: .cancel(Text("No")) { log = "no" })
            }
            Button("Old item") { item = Item(id: 3) }.alert(item: $item) { Alert(title: Text("Item \($0.id)")) }
        }
        .onChange(of: ask) { print("ask \(ask)") }
        .onChange(of: old) { print("old \(old)") }
    }
}
