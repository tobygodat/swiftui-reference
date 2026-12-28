import SwiftUI

@MainActor private enum Printed { static var names: Set<String> = [] }

/// Prints the default gap between two views in a VStack: the height of the stack less the heights of its parts.
private struct Gap: Layout {
    let name: String
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let heights = subviews.map { $0.sizeThatFits(.unspecified).height }
        MainActor.assumeIsolated {
            guard heights.count == 3, Printed.names.insert(name).inserted else { return }
            print(name, String(format: "%.2f", heights[2] - heights[0] - heights[1]), "heights", String(format: "%.2f %.2f", heights[0], heights[1]))
        }
        return CGSize(width: 4, height: 4)
    }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {}
}

/// The default gaps beside text of every style and of many sizes, next to body text, a larger title, a symbol and a box.
struct StyleGaps: View {
    private let texts: [(String, AnyView)] = [
        ("largeTitle", AnyView(Text("Word").font(.largeTitle))), ("title", AnyView(Text("Word").font(.title))),
        ("title2", AnyView(Text("Word").font(.title2))), ("title3", AnyView(Text("Word").font(.title3))),
        ("headline", AnyView(Text("Word").font(.headline))), ("body", AnyView(Text("Word").font(.body))),
        ("callout", AnyView(Text("Word").font(.callout))), ("subheadline", AnyView(Text("Word").font(.subheadline))),
        ("footnote", AnyView(Text("Word").font(.footnote))), ("caption", AnyView(Text("Word").font(.caption))),
        ("caption2", AnyView(Text("Word").font(.caption2))),
        ("bold body", AnyView(Text("Word").bold())), ("bold title", AnyView(Text("Word").font(.title.bold()))),
        ("rounded body", AnyView(Text("Word").font(.system(.body, design: .rounded)))),
        ("serif body", AnyView(Text("Word").font(.system(.body, design: .serif)))),
        ("monospaced body", AnyView(Text("Word").font(.system(.body, design: .monospaced)))),
        ("two lines", AnyView(Text("Word\nWord"))), ("spaced lines", AnyView(Text("Word").lineSpacing(10))),
        ("button", AnyView(Button("Word") {})), ("large title button", AnyView(Button("Word") {}.font(.largeTitle))),
        ("label", AnyView(Label("Word", systemImage: "star"))), ("padded", AnyView(Text("Word").padding(4))),
        ("framed", AnyView(Text("Word").frame(height: 40))), ("on a color", AnyView(Text("Word").background(.yellow))),
        ("row of body and title", AnyView(HStack { Text("Word"); Text("Word").font(.title) })),
    ]
    private let sizes: [Double] = [9, 11, 12, 13, 14, 15, 16, 17, 18, 20, 22, 24, 26, 28, 30, 34, 40, 48, 60]
    private let beside: [(String, AnyView)] = [
        ("body", AnyView(Text("Word"))), ("title", AnyView(Text("Word").font(.title))), ("star", AnyView(Image(systemName: "star"))),
        ("box", AnyView(Color.red.frame(width: 20, height: 8))),
    ]
    var body: some View {
        let all = texts + sizes.map { ("system \(Int($0))", AnyView(Text("Word").font(.system(size: $0)))) }
        VStack(spacing: 0) {
            Text("Gaps")
            ZStack {
                ForEach(all, id: \.0) { name, view in
                    ForEach(beside, id: \.0) { other, neighbour in
                        Gap(name: "\(name) over \(other)") { view; neighbour; VStack { view; neighbour } }
                        Gap(name: "\(other) over \(name)") { neighbour; view; VStack { neighbour; view } }
                    }
                }
            }
            .accessibilityHidden(true)
        }
    }
}
