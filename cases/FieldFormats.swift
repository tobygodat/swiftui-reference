import SwiftUI
import UIKit

/// What fields with a percent, currency, integer or optional format read from text that leaves out or adds a sign.
struct FieldFormats: View {
    @State private var share = 0.25
    @State private var price = 9.9
    @State private var count = 3
    @State private var maybe: Double? = 2
    private let us = Locale(identifier: "en_US")

    var body: some View {
        VStack {
            TextField("Share", value: $share, format: .percent.locale(us))
            TextField("Price", value: $price, format: .currency(code: "USD").locale(us))
            TextField("Count", value: $count, format: .number.locale(us))
            TextField("Maybe", value: $maybe, format: .number.locale(us), prompt: Text("Any"))
            Text(verbatim: "\(share) \(price) \(count) \(maybe.map { "\($0)" } ?? "nil")")
            HStack {
                ForEach(["50", "40%", "$7.25", "7.5", "abc", ""], id: \.self) { text in
                    Button("Type \(text)") { type(text) }
                }
            }
            Spacer()
        }
        .onChange(of: share) { print("share \($0) to \($1)") }
        .onChange(of: price) { print("price \($0) to \($1)") }
        .onChange(of: count) { print("count \($0) to \($1)") }
        .onChange(of: maybe) { print("maybe \($0.map { "\($0)" } ?? "nil") to \($1.map { "\($0)" } ?? "nil")") }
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
