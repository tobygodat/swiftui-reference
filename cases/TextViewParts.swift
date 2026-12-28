import SwiftUI
import UIKit

private struct Editor: UIViewRepresentable {
    @MainActor final class Coordinator: NSObject, UITextViewDelegate {
        func textView(_ view: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool { print("should change", range, text); return true }
        func textViewDidChange(_ view: UITextView) { print("changed", view.text!, view.selectedRange) }
        func textViewDidChangeSelection(_ view: UITextView) { print("selection", view.selectedRange) }
        func textViewDidBeginEditing(_ view: UITextView) { print("begins", view.selectedRange) }
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> UITextView {
        let view = UITextView()
        view.text = "Hello there"
        view.font = .systemFont(ofSize: 17)
        view.accessibilityLabel = "Notes"
        view.delegate = context.coordinator
        TextViewParts.view = view
        return view
    }

    func updateUIView(_ view: UITextView, context: Context) {}
}

/// The selection, insets and sizes of a `UITextView`, and the order of its delegate's calls.
struct TextViewParts: View {
    static var view: UITextView!

    func show(_ name: String) {
        let view = Self.view!, inset = view.textContainerInset
        print(name, "selection", view.selectedRange, "container", view.textContainer.size.width, "padding", view.textContainer.lineFragmentPadding)
        print(name, "insets", inset.top, inset.left, inset.bottom, inset.right, "adjusted", view.adjustedContentInset.top, view.adjustedContentInset.bottom)
        let caret = view.caretRect(for: view.beginningOfDocument)
        print(name, "text starts", caret.minX, caret.minY, "caret height", caret.height)
        print(name, "content", view.contentSize.width, view.contentSize.height, "fits", view.sizeThatFits(CGSize(width: 300, height: 1000)).height)
    }

    var body: some View {
        VStack {
            HStack {
                Button("Show") { show("now") }
                Button("Select") { Self.view.selectedRange = NSRange(location: 1, length: 3); show("selected") }
                Button("Insert") { Self.view.insertText("X"); show("inserted") }
                Button("Past") { Self.view.selectedRange = NSRange(location: 90, length: 3); show("past the end") }
                Button("Set") { Self.view.text = "New"; show("set") }
                Button("Bare") { Self.view.textContainerInset = .zero; Self.view.textContainer.lineFragmentPadding = 0; Self.view.setNeedsLayout(); Self.view.layoutIfNeeded(); show("bare") }
            }
            Editor().frame(width: 300, height: 120)
            Spacer()
        }
    }
}
