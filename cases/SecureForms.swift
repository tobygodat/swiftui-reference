import SwiftUI

struct SecureForms: View {
    @State private var password = ""
    @State private var saved = "abc"
    @State private var shows = false
    @State private var sent = 0

    var body: some View {
        VStack(spacing: 12) {
            Text("Has \(password.count) characters")
            SecureField("Password", text: $password)
            SecureField("Saved", text: $saved).textFieldStyle(.roundedBorder)
            SecureField("", text: $password, prompt: Text("Prompted"))
            SecureField(text: $password) { Text("Labelled") }
            if shows { TextField("Token", text: $password) } else { SecureField("Token", text: $password) }
            Toggle("Show", isOn: $shows)
            TextField("Plain", text: $saved, prompt: Text("Plain prompt"))
            Button("Clear") { password = "" }
            Text("Saved \(saved)")
        }
        .onSubmit { sent += 1; print("sent \(sent)") }
    }
}
