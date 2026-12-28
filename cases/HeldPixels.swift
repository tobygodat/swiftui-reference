import SwiftUI

/// Stands still a part of the way, so that a recording can be made of a moment in the middle.
struct Hold: CustomAnimation {
    nonisolated(unsafe) static var part = 0.25

    func animate<V: VectorArithmetic>(value: V, time: TimeInterval, context: inout AnimationContext<V>) -> V? {
        Self.part >= 1 ? nil : value.scaled(by: Self.part)
    }
}

struct Steps: View {
    let go: () -> Void
    var body: some View {
        HStack {
            Button("Go") { Hold.part = 0.25; withAnimation(Animation(Hold()), go) }
            Button("Half") { Hold.part = 0.5 }
            Button("Most") { Hold.part = 0.9 }
            Button("End") { Hold.part = 1 }
        }
    }
}

struct Box: View {
    let name: String
    init(_ name: String) { self.name = name }
    var body: some View { Color.gray.accessibilityElement().accessibilityLabel(name) }
}

let red = Color(red: 1, green: 0, blue: 0), blue = Color(red: 0, green: 0, blue: 1)

struct Tile<Content: View>: View {
    let name: String
    @ViewBuilder let content: Content
    var body: some View {
        content.frame(width: 40, height: 40).background(.white).accessibilityElement().accessibilityLabel(name)
    }
}

struct HeldPixels: View {
    @State private var on = false
    var body: some View {
        VStack(spacing: 6) {
            Steps { on.toggle() }
            Tile(name: "color") { on ? blue : red }
            Tile(name: "fill") { Rectangle().fill(on ? blue : red) }
            Tile(name: "clear") { on ? red : Color.clear }
            Tile(name: "opacity") { Color.black.opacity(on ? 1 : 0) }
            Tile(name: "faded") { Color.black.frame(width: 40, height: 40).opacity(on ? 1 : 0.2) }
            Tile(name: "trim") { Circle().trim(from: 0, to: on ? 1 : 0).stroke(red, lineWidth: 10).padding(5) }
            Tile(name: "corners") { RoundedRectangle(cornerRadius: on ? 20 : 0).fill(red) }
            Tile(name: "gradient") { LinearGradient(colors: [on ? blue : red, on ? blue : red], startPoint: .top, endPoint: .bottom) }
            Tile(name: "line") { Rectangle().stroke(red, lineWidth: on ? 40 : 0) }
            Tile(name: "branch") { if on { blue } else { red } }
            Tile(name: "appears") { if on { Color.black.transition(.opacity) } }
        }.frame(maxWidth: .infinity, maxHeight: .infinity).background(.white)
    }
}
