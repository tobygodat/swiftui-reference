import SwiftUI

struct LinkForms: View {
    @State private var opened = "nothing"
    @State private var taps = 0
    private let site = URL(string: "https://example.com/a")!

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Opened \(opened)")
            Link("Site", destination: site)
            Link(destination: URL(string: "https://example.com/b")!) { Label("Guide", systemImage: "book") }
            Link(destination: URL(string: "mailto:a@example.com")!) {
                VStack(alignment: .leading) { Text("Mail"); Text("a@example.com").font(.caption) }
            }
            Link("Off", destination: site).disabled(true)
            Link("Styled", destination: site).buttonStyle(.borderedProminent)
            Link("Inner", destination: site)
                .environment(\.openURL, OpenURLAction { url in print("inner \(url)"); return .discarded })
        }
        .environment(\.openURL, OpenURLAction { url in
            taps += 1
            opened = "\(taps) \(url.absoluteString)"
            return .handled
        })
    }
}
