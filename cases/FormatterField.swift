import SwiftUI
import UIKit

/// When a field with a formatter or a format changes its value, and what it shows for text that is no number.
struct FormatterField: View {
    @State private var amount = 12.5
    @State private var price = 12.5
    @State private var note = ""
    private let formatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = Locale(identifier: "en_US")
        return formatter
    }()

    var body: some View {
        VStack {
            TextField("Amount", value: $amount, formatter: formatter).onSubmit { print("submit amount") }
            Text(verbatim: "amount \(amount)")
            TextField("Price", value: $price, format: .number.locale(Locale(identifier: "en_US"))).onSubmit { print("submit price") }
            Text(verbatim: "price \(price)")
            TextField("Note", text: $note)
            HStack {
                ForEach(["80", "abc", "", "1,234.5", "80abc"], id: \.self) { text in
                    Button("Type \(text)") { type(text) }
                }
            }
            Button("Return") { if let field = focused() { print("return \(field.delegate?.textFieldShouldReturn?(field) ?? true)") } }
            Button("Set 99.25") { amount = 99.25; price = 99.25 }
            Spacer()
        }
        .onChange(of: amount) { print("amount \($0) to \($1)") }
        .onChange(of: price) { print("price \($0) to \($1)") }
    }

    func focused() -> UITextField? {
        func find(_ view: UIView) -> UITextField? {
            if let field = view as? UITextField, field.isFirstResponder { return field }
            return view.subviews.lazy.compactMap(find).first
        }
        return UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first.flatMap(find)
    }

    func type(_ text: String) {
        guard let field = focused() else { print("no field"); return }
        field.selectAll(nil)
        if text.isEmpty { field.deleteBackward() } else { field.insertText(text) }
    }
}
