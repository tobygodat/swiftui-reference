import SwiftUI
import UIKit

private final class Inner: UIViewController {
    let name: String
    init(name: String) { self.name = name; super.init(nibName: nil, bundle: nil) }
    required init?(coder: NSCoder) { fatalError() }

    func show(_ moment: String) {
        let above = parent.map { "parent presented \($0.isBeingPresented) dismissed \($0.isBeingDismissed)" } ?? "no parent"
        print(name, moment, "presented", isBeingPresented, "dismissed", isBeingDismissed, "out", isMovingFromParent, "presenting", presentingViewController != nil, above)
    }

    override func viewWillAppear(_ animated: Bool) { super.viewWillAppear(animated); show("will appear") }
    override func viewDidAppear(_ animated: Bool) { super.viewDidAppear(animated); show("did appear") }
    override func viewWillDisappear(_ animated: Bool) { super.viewWillDisappear(animated); show("will disappear") }
    override func viewDidDisappear(_ animated: Bool) { super.viewDidDisappear(animated); show("did disappear") }
}

private struct Hosted: UIViewControllerRepresentable {
    let name: String
    func makeUIViewController(context: Context) -> Inner { Inner(name: name) }
    func updateUIViewController(_ controller: Inner, context: Context) {}
}

/// What a controller inside SwiftUI knows about its coming and going, in a sheet and behind an `if`.
struct HostedStates: View {
    @State private var sheet = false
    @State private var inline = false

    var body: some View {
        VStack {
            Button("Sheet") { sheet = true }
            Button("Inline") { inline.toggle() }
            if inline { Hosted(name: "inline").frame(height: 50) }
        }
        .sheet(isPresented: $sheet, onDismiss: { print("sheet dismissed") }) {
            VStack { Button("Close") { sheet = false }; Hosted(name: "sheet") }
        }
    }
}
