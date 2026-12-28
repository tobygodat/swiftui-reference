import SwiftUI

/// What selectable text changes: its size, its elements, and which touches still reach the views around it. Needs real touches.
struct TextSelects: View {
    var body: some View {
        VStack(spacing: 20) {
            Text("Plain words").onTapGesture { print("tap plain") }
            Text("Chosen words").textSelection(.enabled).onTapGesture { print("tap chosen") }
            Text("Refused words").textSelection(.enabled).textSelection(.disabled).onTapGesture { print("tap refused") }
            VStack { Text("Inner words") }.textSelection(.enabled).onTapGesture { print("tap around") }
            Button { print("button") } label: { Text("Button words").textSelection(.enabled) }
            Text("Held words").textSelection(.enabled).onLongPressGesture { print("long press") }
        }
    }
}
