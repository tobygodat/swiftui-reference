import SwiftUI
import UIKit

/// The keyboard and its toolbar are outside the app's window, so this looks for a label in every window and in the field's accessory view.
@MainActor func look(for label: String) {
    var seen = Set<ObjectIdentifier>(), frames: [String] = [], accessory = false
    func visit(_ object: NSObject) {
        guard seen.insert(ObjectIdentifier(object)).inserted else { return }
        if object.isAccessibilityElement, object.accessibilityLabel == label {
            let f = object.accessibilityFrame
            frames.append(String(format: "%.2f %.2f %.2f %.2f", f.minX, f.minY, f.width, f.height))
            return
        }
        for case let child as NSObject in object.accessibilityElements ?? [] { visit(child) }
        guard let view = object as? UIView, !view.isHidden else { return }
        if view.isFirstResponder, let bar = view.inputAccessoryView {
            accessory = true
            visit(bar)
        }
        view.subviews.forEach(visit)
    }
    for case let scene as UIWindowScene in UIApplication.shared.connectedScenes { scene.windows.forEach(visit) }
    print("look \(label)", frames.isEmpty ? "not found" : frames.joined(separator: ", "), "accessory view \(accessory)")
}

struct Form: View {
    let name: String
    let bar: Bool
    @State private var text = ""
    @FocusState private var focused: Bool

    var body: some View {
        VStack {
            TextField("Field", text: $text).focused($focused)
            Button("Focus") { focused = true }
            Button("Look") { look(for: "Done \(name)") }
            Button("Unfocus") { focused = false }
            Text(focused ? "focused" : "not focused")
        }
        .toolbar {
            if bar {
                ToolbarItemGroup(placement: .keyboard) {
                    Text("Hint \(name)").onAppear { print("appear hint \(name)") }
                    Button("Done \(name)") { focused = false }
                }
            }
        }
    }
}

struct KeyboardToolbar: View {
    @State private var page = 0

    var body: some View {
        VStack {
            Button("Next") { page += 1 }
            switch page {
            case 0: Form(name: "none", bar: false)
            case 1: Form(name: "plain", bar: true)
            default: NavigationStack { Form(name: "stack", bar: true) }
            }
        }
    }
}
