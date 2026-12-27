import SwiftUI

struct EditorForms: View {
    @State private var text = "First line\nSecond line"
    @State private var empty = ""

    var body: some View {
        VStack(spacing: 12) {
            Text("Lines \(text.split(separator: "\n").count)")
            TextEditor(text: $text).frame(height: 120).accessibilityLabel("Notes")
            TextEditor(text: $empty).frame(width: 200, height: 60).accessibilityLabel("Empty")
            TextEditor(text: .constant("Fixed")).frame(minHeight: 80).accessibilityLabel("Constant")
            TextField("Wide", text: $text, axis: .vertical).lineLimit(2...4)
            Button("Reset") { text = "One" }
            Text("Empty holds \(empty)")
        }
    }
}
