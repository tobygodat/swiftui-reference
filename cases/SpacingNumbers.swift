import SwiftUI

/// Prints the distance iOS prefers between each view and the next, both ways round.
struct Pairs: Layout {
    let page: String, names: [String]
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        for (i, a) in subviews.enumerated() {
            for (j, b) in subviews.enumerated() {
                let down = a.spacing.distance(to: b.spacing, along: .vertical), over = a.spacing.distance(to: b.spacing, along: .horizontal)
                Said.once("~\(page) \(names[i]) then \(names[j]): \(String(format: "%.3f %.3f", down, over))")
            }
        }
        return CGSize(width: 340, height: 600)
    }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for view in subviews {
            view.place(at: CGPoint(x: bounds.minX, y: y), anchor: .topLeading, proposal: ProposedViewSize(width: 340, height: nil))
            y += view.sizeThatFits(ProposedViewSize(width: 340, height: nil)).height + 2
        }
    }
}

enum Said {
    nonisolated(unsafe) static var lines: Set<String> = []
    static func once(_ line: String) { if lines.insert(line).inserted { print(line) } }
}

/// The default spacing between kinds of views, as a custom layout reads it.
struct SpacingNumbers: View {
    @State private var page = 0
    @State private var on = true
    @State private var value = 0.5
    @State private var text = "a"
    var body: some View {
        VStack(spacing: 0) {
            Button("Next") { page += 1 }.frame(height: 40)
            switch page {
            case 0:
                Pairs(page: "text", names: ["body", "title", "caption", "bold", "two lines", "color", "image"]) {
                    Text("a"); Text("a").font(.title); Text("a").font(.caption); Text("a").bold(); Text("a\nb"); Color.red.frame(width: 20, height: 20); Image(systemName: "star")
                }
            case 1:
                Pairs(page: "controls", names: ["text", "button", "bordered", "toggle", "slider", "stepper", "field", "progress", "label"]) {
                    Text("a"); Button("b") {}; Button("c") {}.buttonStyle(.bordered); Toggle("d", isOn: $on); Slider(value: $value); Stepper("e", value: $value)
                    TextField("f", text: $text); ProgressView(value: 0.5); Label("g", systemImage: "star")
                }
            case 2:
                Pairs(page: "wrapped", names: ["text", "padded", "framed", "background", "stack of texts", "empty stack", "divider", "shape", "group box", "zero"]) {
                    Text("a"); Text("a").padding(); Text("a").frame(width: 50, height: 30); Text("a").background(Color.red); VStack { Text("a"); Text("b") }
                    VStack {}; Divider(); Circle().frame(width: 20, height: 20); GroupBox { Text("a") }; Text("a").padding(0)
                }
            default:
                Pairs(page: "rows", names: ["row of texts", "row of colors", "layers", "scroll", "fixed", "offset"]) {
                    HStack { Text("a"); Text("b") }; HStack { Color.red.frame(width: 20, height: 20); Color.blue.frame(width: 20, height: 20) }
                    ZStack { Color.red.frame(width: 20, height: 20); Text("a") }; ScrollView { Text("a") }.frame(height: 40); Text("a").fixedSize(); Text("a").offset(y: 5)
                }
            }
        }
    }
}
