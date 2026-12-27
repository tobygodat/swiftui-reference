import SwiftUI

struct AlertField: View {
    @State private var one = false
    @State private var two = false
    @State private var name = "Ann"
    @State private var note = ""
    var body: some View {
        VStack {
            Text("Name \(name)")
            Button("Rename") { one = true }
                .alert("Rename", isPresented: $one) {
                    TextField("Name", text: $name)
                    Button("Save") { print("save \(name)") }
                    Button("Cancel", role: .cancel) {}
                } message: { Text("Type a name.") }
            Button("Two fields") { two = true }
                .alert("Two", isPresented: $two) {
                    TextField("Name", text: $name)
                    TextField("Note", text: $note)
                    Button("Done") {}
                }
        }
    }
}
