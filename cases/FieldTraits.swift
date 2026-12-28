import SwiftUI
import UIKit

/// Prints what each modifier sets on the text field that SwiftUI makes.
struct FieldTraits: View {
    @State private var text = ""
    @State private var off = false
    var body: some View {
        VStack(spacing: 6) {
            Button("Read") { read() }
            Button("Switch") { off.toggle() }
            Group {
                field("plain")
                field("number").keyboardType(.numberPad)
                field("decimal").keyboardType(.decimalPad)
                field("email").keyboardType(.emailAddress).textContentType(.emailAddress).textInputAutocapitalization(.never)
                field("url").keyboardType(.URL)
                field("words").textInputAutocapitalization(.words)
                field("characters").textInputAutocapitalization(.characters)
                field("old none").autocapitalization(.none)
                field("nil caps").textInputAutocapitalization(nil)
            }
            Group {
                field("no correction").autocorrectionDisabled()
                field("switched correction").autocorrectionDisabled(off)
                field("old correction").disableAutocorrection(true)
                field("nil correction").disableAutocorrection(nil)
                field("go").submitLabel(.go)
                field("search").submitLabel(.search)
                field("done").submitLabel(.done)
                VStack { field("inherits"); field("inner wins").keyboardType(.default).textInputAutocapitalization(.sentences).submitLabel(.send) }
                    .keyboardType(.phonePad).textInputAutocapitalization(.never).submitLabel(.next).autocorrectionDisabled()
                SecureField("secure", text: $text)
                SecureField("secure new", text: $text).textContentType(.newPassword).keyboardType(.asciiCapable)
            }
        }
        .padding(.horizontal)
    }

    private func field(_ name: String) -> some View { TextField(name, text: $text) }

    private func read() {
        for case let scene as UIWindowScene in UIApplication.shared.connectedScenes {
            for window in scene.windows { visit(window) }
        }
    }

    private func visit(_ view: UIView) {
        if let field = view as? UITextField {
            let name = field.placeholder ?? field.attributedPlaceholder?.string ?? "?"
            print("\(name): keyboard \(field.keyboardType.rawValue) caps \(field.autocapitalizationType.rawValue) correction \(field.autocorrectionType.rawValue) spelling \(field.spellCheckingType.rawValue) return \(field.returnKeyType.rawValue) content \(field.textContentType?.rawValue ?? "nil") secure \(field.isSecureTextEntry)")
        }
        view.subviews.forEach(visit)
    }
}
