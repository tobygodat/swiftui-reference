import SwiftUI
import UIKit

@MainActor final class Form1: ObservableObject {
    var plain = "one" { didSet { print("plain is \(plain)") } }
    var isOn = true { didSet { print("isOn is \(isOn)") } }
    @Published var announced = "two" { didSet { print("announced is \(announced)") } }
}

struct Inputs: View {
    @ObservedObject var form: Form1
    let turn: Int
    var body: some View {
        let _ = print("inputs read \(form.plain) \(form.isOn) \(form.announced)")
        TextField("Plain", text: $form.plain)
        TextField("Announced", text: $form.announced)
        Toggle("Switch", isOn: $form.isOn)
        Text("Reads \(form.plain) \(form.isOn ? "on" : "off") \(form.announced)")
        Text("Turn \(turn)")
    }
}

/// What a text field and a toggle show when they write to a property that isn't @Published, before and after something else redraws them.
struct PlainFields: View {
    @StateObject private var form = Form1()
    @State private var turn = 0
    var body: some View {
        VStack(spacing: 16) {
            Button("Type") { type("abc") }
            Button("Turn") { turn += 1 }
            Button("Leave") { UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil) }
            Inputs(form: form, turn: turn)
            Spacer()
        }
        .padding(.horizontal, 16)
    }

    /// Puts the text into the focused field as the keyboard would, one letter at a time.
    private func type(_ text: String) {
        func find(_ view: UIView) -> UITextField? {
            if let field = view as? UITextField, field.isFirstResponder { return field }
            return view.subviews.lazy.compactMap(find).first
        }
        guard let field = UIApplication.shared.connectedScenes.compactMap({ ($0 as? UIWindowScene)?.keyWindow }).first.flatMap(find) else { return print("no field") }
        for letter in text { field.insertText(String(letter)) }
    }
}
