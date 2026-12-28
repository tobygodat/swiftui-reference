import SwiftUI

/// Whether dragging a scroll view takes the focus from its text field, and where the keyboard leaves the bottom. Needs real touches.
struct KeyboardScrolls: View {
    @State private var mode = "none"
    @State private var list = false
    @State private var street = ""
    @FocusState private var focused: Bool

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button("List") { list = true }
                ForEach(["automatic", "immediately", "interactively", "never"], id: \.self) { name in Button(name) { mode = name } }
            }.frame(height: 40)
            TextField("Street", text: $street).focused($focused).frame(height: 40)
            switch mode {
            case "automatic": rows.scrollDismissesKeyboard(.automatic)
            case "immediately": rows.scrollDismissesKeyboard(.immediately)
            case "interactively": rows.scrollDismissesKeyboard(.interactively)
            case "never": rows.scrollDismissesKeyboard(.never)
            default: rows
            }
            Text("Foot").frame(height: 30)
        }
        .overlay(alignment: .top) {
            Color.clear.frame(width: 200, height: 100).accessibilityElement().accessibilityLabel("Area").padding(.top, 180).allowsHitTesting(false)
        }
        .onChange(of: focused) { print("focused \(focused)") }
    }

    @ViewBuilder private var rows: some View {
        Group {
            if list {
                List(0..<60, id: \.self) { Text("row \($0)") }
            } else {
                ScrollView { VStack(spacing: 0) { ForEach(0..<60, id: \.self) { Text("row \($0)").frame(maxWidth: .infinity).frame(height: 50) } } }
            }
        }
        .accessibilityHidden(true)
    }
}
