import SwiftUI
import UIKit

struct Press: UIViewRepresentable {
    let action: () -> Void
    final class Coordinator: NSObject {
        var action: () -> Void = {}
        @objc func pressed() { print("pressed"); action() }
        @objc func changed(_ sender: UISwitch) { print("changed \(sender.isOn)") }
    }
    func makeCoordinator() -> Coordinator { Coordinator() }
    func makeUIView(context: Context) -> UIStackView {
        let button = UIButton(type: .system)
        button.setTitle("Press", for: .normal)
        button.addTarget(context.coordinator, action: #selector(Coordinator.pressed), for: .touchUpInside)
        let closure = UIButton(configuration: .filled(), primaryAction: UIAction(title: "Closure") { _ in print("closure") })
        let toggle = UISwitch()
        toggle.accessibilityLabel = "Toggle"
        toggle.addTarget(context.coordinator, action: #selector(Coordinator.changed(_:)), for: .valueChanged)
        let stack = UIStackView(arrangedSubviews: [button, closure, toggle])
        stack.axis = .vertical
        return stack
    }
    func updateUIView(_ view: UIStackView, context: Context) { context.coordinator.action = action }
}

struct Search: UIViewRepresentable {
    @Binding var text: String
    final class Coordinator: NSObject, UISearchBarDelegate {
        @Binding var text: String
        init(_ text: Binding<String>) { _text = text }
        func searchBar(_ bar: UISearchBar, textDidChange searchText: String) { print("change \(searchText)"); text = searchText }
        func searchBarTextDidBeginEditing(_ bar: UISearchBar) { print("begin") }
        func searchBarTextDidEndEditing(_ bar: UISearchBar) { print("end") }
    }
    func makeCoordinator() -> Coordinator { Coordinator($text) }
    func makeUIView(context: Context) -> UISearchBar { let bar = UISearchBar(); bar.delegate = context.coordinator; bar.placeholder = "Find"; return bar }
    func updateUIView(_ bar: UISearchBar, context: Context) { bar.text = text }
}

struct Notes: UIViewRepresentable {
    @Binding var text: String
    final class Coordinator: NSObject, UITextViewDelegate {
        @Binding var text: String
        init(_ text: Binding<String>) { _text = text }
        func textViewDidChange(_ view: UITextView) { print("notes \(view.text ?? "nil")"); text = view.text }
        func textViewDidBeginEditing(_ view: UITextView) { print("notes begin") }
        func textViewDidEndEditing(_ view: UITextView) { print("notes end") }
    }
    func makeCoordinator() -> Coordinator { Coordinator($text) }
    func makeUIView(context: Context) -> UITextView {
        let view = UITextView(); view.delegate = context.coordinator; view.accessibilityLabel = "Notes"; return view
    }
    func updateUIView(_ view: UITextView, context: Context) { view.text = text }
}

struct UIViewTargets: View {
    @State private var count = 0
    @State private var text = ""
    @State private var notes = "old"
    var body: some View {
        VStack {
            Press { count += 1 }.frame(width: 200, height: 150)
            Text("Count \(count)")
            Search(text: $text)
            Text("Finding \(text)")
            Notes(text: $notes).frame(height: 60)
            Text("Notes \(notes)")
        }
    }
}
