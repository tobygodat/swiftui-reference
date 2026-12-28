import SwiftUI

/// Prints the size of its child in a space of 200 by 120 points, and without a proposal.
private struct Measure: Layout {
    let name: String
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        CGSize(width: 200, height: 60)
    }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let child = subviews.first else { return print(name, "no view") }
        let given = child.sizeThatFits(ProposedViewSize(width: 200, height: 120)), alone = child.sizeThatFits(.unspecified)
        MainActor.assumeIsolated {
            guard Printed.names.insert(name).inserted else { return }
            print(name, "in 200 by 120: \(given.width) \(given.height), alone: \(alone.width) \(alone.height)")
        }
        child.place(at: bounds.origin, proposal: ProposedViewSize(width: 200, height: 60))
    }
}

@MainActor private enum Printed { static var names: Set<String> = [] }

/// Images whose name is empty or not in the app.
struct MissingImages: View {
    var body: some View {
        VStack(spacing: 4) {
            ForEach(["", "nowhere"], id: \.self) { name in
                let title = name.isEmpty ? "empty" : "missing"
                Text("\(title) bare")
                Measure(name: "\(title) bare") { Image(name) }
                Text("\(title) resizable")
                Measure(name: "\(title) resizable") { Image(name).resizable() }
                Text("\(title) framed")
                Measure(name: "\(title) framed") { Image(name).resizable().frame(width: 100, height: 100) }
            }
            HStack { Text("before"); Image(""); Text("after") }
            VStack { Text("above"); Image("nowhere"); Text("below") }
        }
    }
}
