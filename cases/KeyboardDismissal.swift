import SwiftUI
import UIKit

struct KeyboardDismissal: View {
    @State private var name = ""
    @FocusState private var focused: Bool

    var body: some View {
        VStack {
            TextField("Name", text: $name, onEditingChanged: { print("editing", $0) }, onCommit: { print("commit") }).focused($focused)
            Button("Focus") { focused = true }
            Button("Send action") {
                print("handled", UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil))
            }
            Button("End editing") {
                let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene
                print("ended", scene?.windows.first?.endEditing(true) as Any)
            }
            Text(focused ? "focused" : "not focused")
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in print("~will hide") }
    }
}
