import SwiftUI

/// Which side the lines of a wrapped text keep to in the label of a button, when nothing sets an alignment.
struct ButtonLines: View {
    @State private var kind = "none"

    var body: some View {
        VStack(spacing: 0) {
            HStack { ForEach(["button", "plain", "bare"], id: \.self) { name in Button("Show \(name)") { kind = name } } }.frame(height: 40)
            Color.white.overlay(alignment: .topLeading) { sample.frame(width: 220, alignment: .leading) }
                .frame(width: 220, height: 120)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Box")
        }
    }

    private var lines: some View {
        VStack(alignment: .leading) {
            Text("HHH")
            Text("HHHHHHHHHH HHHH HHHHHHHHHHHH HHHHHH HHH").onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: {
                print("\(kind): " + [$0.minX, $0.minY, $0.width, $0.height].map { String(format: "%.2f", $0) }.joined(separator: " "))
            }
        }
    }

    @ViewBuilder private var sample: some View {
        switch kind {
        case "button": Button {} label: { lines }
        case "plain": Button {} label: { lines }.buttonStyle(.plain)
        case "bare": lines
        default: EmptyView()
        }
    }
}
