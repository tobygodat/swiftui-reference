import SwiftUI

// Where symbols sit beside text, and in labels and buttons.
struct SymbolRows: View {
    @State private var taps = 0

    func icon(_ name: String, _ label: String) -> some View { Image(systemName: name).accessibilityLabel(label) }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack { icon("star.fill", "row star"); Text("Centered") }
            HStack(spacing: 0) { icon("chevron.right", "row chevron"); icon("circle", "row circle"); icon("ellipsis", "row ellipsis"); Text("Tight") }
            HStack(alignment: .firstTextBaseline) {
                icon("star.fill", "base star"); icon("circle", "base circle"); icon("chevron.down", "base chevron"); icon("ellipsis", "base ellipsis")
                Text("Baseline").font(.title)
            }
            HStack(alignment: .lastTextBaseline) { icon("star.fill", "big star").font(.largeTitle); Text("Last") }
            HStack { icon("cloud.sun.fill", "sized cloud").font(.system(size: 60)); icon("cloud.sun.fill", "framed cloud").frame(width: 80, height: 30) }
            Label { Text("Plain") } icon: { icon("star.fill", "label star") }
            Label { Text("Narrow") } icon: { icon("chevron.right", "label chevron") }
            Label { Text("Wide") } icon: { icon("person.2.fill", "label people") }
            Label { Text("Title") } icon: { icon("star.fill", "title star") }.font(.title)
            Label { Text("Small") } icon: { icon("star.fill", "caption star") }.font(.caption)
            Label { Text("Hidden title") } icon: { icon("star.fill", "only star") }.labelStyle(.iconOnly)
            Label { Text("Hidden icon") } icon: { icon("star.fill", "no star") }.labelStyle(.titleOnly)
            HStack {
                Button { taps += 1 } label: { Image(systemName: "plus") }.accessibilityLabel("Add")
                Button { taps += 1 } label: { Label("Send", systemImage: "paperplane.fill") }
                Button { taps += 1 } label: { Label("Bordered", systemImage: "paperplane.fill") }.buttonStyle(.bordered)
                Button("Star", systemImage: "star") { taps += 1 }.labelStyle(.iconOnly).buttonStyle(.borderedProminent)
            }
            (Text("Before ") + Text(Image(systemName: "star.fill")) + Text(" after")).accessibilityLabel("text with star")
            Text("\(Image(systemName: "star.fill")) \(taps) taps").accessibilityLabel("taps \(taps)")
        }
    }
}

@main struct SymbolRowsApp: App {
    var body: some Scene { WindowGroup { SymbolRows() } }
}
