import SwiftUI
struct Form2: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var log: String
    var body: some View {
        NavigationStack {
            Text("Form body").navigationTitle("Form").navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                    ToolbarItem(placement: .confirmationAction) { Button("Done") { log = "done"; dismiss() } }
                }
        }
    }
}

struct Toolbars: View {
    @State private var log = "none"
    @State private var sheet = false
    var body: some View {
        NavigationStack {
            VStack {
                Text("Log \(log)")
                NavigationLink("Push") {
                    Text("Pushed").navigationTitle("Second").toolbar { ToolbarItem(placement: .primaryAction) { Button("Second item") {} } }
                }
                Button("Sheet") { sheet = true }
            }
            .navigationTitle("Bars")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("Lead") { log = "lead" } }
                ToolbarItem(placement: .topBarTrailing) { Button("Trail") { log = "trail" } }
                ToolbarItem(placement: .bottomBar) { Button("Bottom") { log = "bottom" } }
                ToolbarItem(placement: .principal) { Text("Principal") }
                ToolbarItem { Button("Bare") { log = "bare" } }
            }
            .sheet(isPresented: $sheet) { Form2(log: $log) }
        }
    }
}
