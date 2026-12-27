import SwiftUI
struct DialogForms: View {
    @State private var choose = false
    @State private var titled = false
    @State private var noCancel = false
    @State private var sheet = false
    @State private var log = "none"
    var body: some View {
        VStack {
            Text("Log \(log)")
            Button("Choose") { choose = true }
                .confirmationDialog("Hidden title", isPresented: $choose) {
                    Button("Cancel", role: .cancel) { print("cancel \(choose)"); log = "cancel" }
                    Button("Copy") { print("copy \(choose)"); log = "copy" }
                    Button("Delete", role: .destructive) { log = "delete" }
                }
            Button("Titled") { titled = true }
                .confirmationDialog("Shown title", isPresented: $titled, titleVisibility: .visible) {
                    Button("One") { log = "one" }
                    Button("Cancel", role: .cancel) {}
                } message: { Text("A message") }
            Button("No cancel") { noCancel = true }
                .confirmationDialog("No cancel title", isPresented: $noCancel) { Button("One") { log = "one" }; Button("Two") { log = "two" } }
            Button("Sheet") { sheet = true }
                .actionSheet(isPresented: $sheet) {
                    ActionSheet(title: Text("Sheet title"), message: Text("Sheet message"), buttons: [.default(Text("First")) { log = "first" }, .destructive(Text("Second")), .cancel()])
                }
        }
        .onChange(of: choose) { print("choose \(choose)") }
    }
}
