import SwiftUI
import UIKit

final class Page: UIViewController {
    let name: String
    init(_ name: String) { self.name = name; super.init(nibName: nil, bundle: nil) }
    required init?(coder: NSCoder) { fatalError() }
    override func viewDidLoad() { super.viewDidLoad(); print("viewDidLoad \(name)") }
    override func viewWillAppear(_ animated: Bool) { super.viewWillAppear(animated); print("viewWillAppear \(name)") }
    override func viewDidAppear(_ animated: Bool) { super.viewDidAppear(animated); print("viewDidAppear \(name)") }
    override func viewWillDisappear(_ animated: Bool) { super.viewWillDisappear(animated); print("viewWillDisappear \(name)") }
    override func viewDidDisappear(_ animated: Bool) { super.viewDidDisappear(animated); print("viewDidDisappear \(name)") }
}

struct Wrapped: UIViewControllerRepresentable {
    let title: String
    final class Coordinator { init() { print("coordinator") } }
    func makeCoordinator() -> Coordinator { Coordinator() }
    func makeUIViewController(context: Context) -> Page { print("make"); return Page("page") }
    func updateUIViewController(_ page: Page, context: Context) { print("update \(title)") }
    static func dismantleUIViewController(_ page: Page, coordinator: Coordinator) { print("dismantle") }
}

struct Hosted: UIViewControllerRepresentable {
    let count: Int
    func makeUIViewController(context: Context) -> UIHostingController<Text> { UIHostingController(rootView: Text("hosted \(count)")) }
    func updateUIViewController(_ host: UIHostingController<Text>, context: Context) { host.rootView = Text("hosted \(count)") }
}

struct UIKitControllers: View {
    @State private var count = 0
    @State private var shown = true
    var body: some View {
        VStack {
            if shown { Wrapped(title: "title \(count)").frame(height: 40) }
            Hosted(count: count).frame(height: 60)
            Button("Add") { count += 1 }
            Button("Toggle") { shown.toggle() }
        }
    }
}
