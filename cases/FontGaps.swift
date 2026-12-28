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

/// Whether the font or its size decides the default gap beside text.
struct FontGaps: View {
    private let parts: [(String, AnyView)] = [
        ("body", AnyView(Text("Word"))),
        ("title", AnyView(Text("Word").font(.title))),
        ("caption", AnyView(Text("Word").font(.caption))),
        ("system 17", AnyView(Text("Word").font(.system(size: 17)))),
        ("system 24", AnyView(Text("Word").font(.system(size: 24)))),
        ("Lato 17", AnyView(Text("Word").font(.custom("Lato-Regular", size: 17)))),
        ("Lato 24", AnyView(Text("Word").font(.custom("Lato-Regular", size: 24)))),
        ("Serif 17", AnyView(Text("Word").font(.custom("InstrumentSerif-Regular", size: 17)))),
        ("Serif 24", AnyView(Text("Word").font(.custom("InstrumentSerif-Regular", size: 24)))),
        ("box", AnyView(Color.red.frame(width: 20, height: 8))),
    ]
    var body: some View {
        VStack(spacing: 0) {
            Text("Gaps")
            ZStack {
                ForEach(parts, id: \.0) { above, first in
                    ForEach(parts, id: \.0) { below, second in
                        Gap(name: "\(above) over \(below)") { first; second; VStack { first; second } }
                    }
                }
            }
            .accessibilityHidden(true)
        }
    }
}
