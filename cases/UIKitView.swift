import SwiftUI
import UIKit

struct Field: UIViewRepresentable {
    let text: String

    final class Coordinator {
        init() { print("Coordinator.init") }
        deinit { print("Coordinator.deinit") }
    }

    func makeCoordinator() -> Coordinator { print("makeCoordinator"); return Coordinator() }
    func makeUIView(context: Context) -> UILabel {
        print("makeUIView \(text), enabled \(context.environment.isEnabled)")
        return UILabel()
    }
    func updateUIView(_ view: UILabel, context: Context) {
        print("updateUIView \(view.text ?? "nil") to \(text), enabled \(context.environment.isEnabled)")
        view.text = text
    }
    static func dismantleUIView(_ view: UILabel, coordinator: Coordinator) { print("dismantleUIView \(view.text ?? "nil")") }
}

struct Block: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.isAccessibilityElement = true
        view.accessibilityLabel = "block"
        return view
    }
    func updateUIView(_ view: UIView, context: Context) {}
}

struct UIKitView: View {
    @State private var text = "one"
    @State private var unrelated = 0
    @State private var disabled = false
    @State private var shown = true

    var body: some View {
        VStack {
            Button("Text") { text += "+" }
            Button("Unrelated") { unrelated += 1 }
            Button("Disable") { disabled = true }
            Button("Show or hide") { shown.toggle() }
            Text("Unrelated \(unrelated)")
            if shown { Field(text: text).disabled(disabled).fixedSize() }
            Block().frame(height: 30)
        }
    }
}
