import SwiftUI

/// A view that prints when it runs, and which color scheme it sees.
struct Told: View {
    let name: String
    @Environment(\.colorScheme) private var scheme
    var body: some View {
        let _ = print("\(name): body, \(scheme == .dark ? "dark" : "light")")
        Text("Hello").foregroundStyle(.primary).padding(20).background(Color(uiColor: .systemBackground))
            .onAppear { print("\(name): appears") }
            .onDisappear { print("\(name): disappears") }
            .task { print("\(name): task") }
    }
}

/// What ImageRenderer runs in the view it draws, which color scheme it takes, and how large its pictures are.
struct RendererFacts: View {
    @State private var kept: ImageRenderer<Told>?
    @State private var picture: UIImage?
    @State private var dark = false
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        VStack(spacing: 12) {
            Text("App \(scheme == .dark ? "dark" : "light")")
            Button("Dark") { dark = true }
            Button("Twice") {
                let renderer = ImageRenderer(content: Told(name: "local"))
                print("first \(size(renderer.uiImage))")
                print("second \(size(renderer.uiImage))")
            }
            Button("Keep") {
                let renderer = ImageRenderer(content: Told(name: "kept"))
                kept = renderer
                picture = renderer.uiImage
                print("kept \(size(picture))")
            }
            Button("Told dark") {
                let renderer = ImageRenderer(content: Told(name: "told").environment(\.colorScheme, .dark))
                picture = renderer.uiImage
            }
            Button("Sizes") { sizes() }
            if let picture { Image(uiImage: picture).accessibilityElement().accessibilityLabel("Picture") }
        }
        .preferredColorScheme(dark ? .dark : .light)
    }

    private func size(_ image: UIImage?) -> String {
        image.map { String(format: "%.2f x %.2f at %.0f", $0.size.width, $0.size.height, $0.scale) } ?? "nil"
    }

    private func say(_ name: String, _ view: some View, in proposal: ProposedViewSize? = nil) {
        let renderer = ImageRenderer(content: view)
        if let proposal { renderer.proposedSize = proposal }
        print("\(name): \(size(renderer.uiImage))")
    }

    private func sizes() {
        let hundred = ProposedViewSize(width: 100, height: nil)
        print("proposed at first: \(ImageRenderer(content: Text("Hello")).proposedSize == .unspecified ? "unspecified" : "something else"), scale \(ImageRenderer(content: Text("Hello")).scale)")
        say("text", Text("Hello"))
        say("text at scale 3", Text("Hello").environment(\.displayScale, 3))
        say("color", Color.red)
        say("color 100 wide", Color.red, in: hundred)
        say("reader", GeometryReader { _ in Color.red })
        say("reader 100 wide", GeometryReader { _ in Color.red }, in: hundred)
        say("stack", VStack { Color.red; Text("Hello") })
        say("stack 100 wide", VStack { Color.red; Text("Hello") }, in: hundred)
        say("long text 100 wide", Text("Hello there, this is a longer text"), in: hundred)
        say("empty", EmptyView())
        say("clear 0 x 0", Color.clear.frame(width: 0, height: 0))
    }
}
