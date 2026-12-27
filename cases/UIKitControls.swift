import SwiftUI
import UIKit

struct Entry: UIViewRepresentable {
    @Binding var text: String
    final class Coordinator: NSObject, UITextFieldDelegate {
        var parent: Entry
        init(_ parent: Entry) { self.parent = parent }
        func textFieldDidChangeSelection(_ field: UITextField) { parent.text = field.text ?? "" }
        func textFieldShouldReturn(_ field: UITextField) -> Bool { print("return"); field.resignFirstResponder(); return true }
    }
    func makeCoordinator() -> Coordinator { Coordinator(self) }
    func makeUIView(context: Context) -> UITextField {
        let field = UITextField()
        field.placeholder = "Entry"
        field.delegate = context.coordinator
        return field
    }
    func updateUIView(_ field: UITextField, context: Context) { field.text = text }
}

struct Lines: UIViewRepresentable {
    let text: String, lines: Int
    func makeUIView(context: Context) -> UILabel { let label = UILabel(); label.numberOfLines = lines; label.font = .preferredFont(forTextStyle: .body); return label }
    func updateUIView(_ label: UILabel, context: Context) { label.text = text }
}

struct Spinner: UIViewRepresentable {
    let spinning: Bool
    func makeUIView(context: Context) -> UIActivityIndicatorView {
        let view = UIActivityIndicatorView(style: .large)
        view.isAccessibilityElement = true
        view.accessibilityLabel = "spinner"
        return view
    }
    func updateUIView(_ view: UIActivityIndicatorView, context: Context) {
        if spinning { view.startAnimating() } else { view.stopAnimating() }
        print("animating", view.isAnimating, view.isHidden, view.intrinsicContentSize)
    }
}

struct Named: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 50, height: 50))
        view.isAccessibilityElement = true
        view.accessibilityLabel = "plain view"
        return view
    }
    func updateUIView(_ view: UIView, context: Context) {}
}

struct UIKitControls: View {
    @State private var text = "abc"
    @State private var spinning = true
    var body: some View {
        VStack {
            Entry(text: $text)
            Text("Typed \(text)")
            Lines(text: "Short", lines: 1).fixedSize()
            Lines(text: "A longer line of text that has to wrap because it does not fit on one line of the phone", lines: 0)
                .frame(width: 200).fixedSize(horizontal: false, vertical: true)
            Spinner(spinning: spinning)
            Button("Stop") { spinning = false }
            Button("Set") { text = "from SwiftUI" }
            Named().frame(maxHeight: 60)
        }
    }
}
