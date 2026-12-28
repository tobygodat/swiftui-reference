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

struct Moves: View {
    let on: Bool
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Box("offset").frame(width: 20, height: 20).offset(x: on ? 100 : 0, y: on ? 8 : 0)
            Box("width").frame(width: on ? 200 : 40, height: 20)
            Box("height").frame(width: 40, height: on ? 40 : 20)
            Box("padding").frame(width: 20, height: 20).padding(.leading, on ? 60 : 0)
            Box("aligned").frame(width: 20, height: 20).frame(maxWidth: .infinity, alignment: on ? .trailing : .leading)
            Box("scale").frame(width: 20, height: 20).scaleEffect(on ? 3 : 1, anchor: .leading)
            Box("rotate").frame(width: 60, height: 20).rotationEffect(.degrees(on ? 90 : 0))
            Box("positioned").frame(width: 20, height: 20).position(x: on ? 200 : 20, y: 10).frame(height: 20)
            Box("ratio").aspectRatio(on ? 4 : 1, contentMode: .fit).frame(height: 20)
            HStack(spacing: on ? 60 : 0) { Box("left").frame(width: 20, height: 20); Box("right").frame(width: 20, height: 20) }
            HStack(spacing: 0) {
                if on { Spacer() }
                Box("pushed").frame(width: 20, height: 20)
            }
            Box("limits").frame(minWidth: 0, maxWidth: on ? 300 : 60).frame(height: 20)
            Box("width or none").frame(width: on ? 100 : nil, height: 20)
        }.frame(width: 340, alignment: .leading)
    }
}

struct Letters: View {
    let on: Bool
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("font size").font(.system(size: on ? 34 : 17))
            Text(on ? "a longer text" : "text")
            Text("wraps when the text around it gets less space").frame(width: on ? 160 : 340)
            Text("in a column").frame(maxWidth: .infinity, alignment: on ? .trailing : .leading)
            if on { Box("branch").frame(width: 100, height: 20) } else { Box("branch").frame(width: 20, height: 20) }
            Box("under").frame(width: 20, height: 20)
        }.frame(width: 340, alignment: .leading)
    }
}

struct Rows: View {
    let on: Bool
    var body: some View {
        HStack(spacing: 4) {
            ForEach(on ? ["c", "a", "d", "b"] : ["a", "b", "c"], id: \.self) { Box($0).frame(width: 40, height: 20) }
        }
    }
}

struct HeldFrames: View {
    @State private var page = 0
    @State private var on = false
    var body: some View {
        VStack {
            Steps { on.toggle() }
            Button("Next") { page += 1; on = false }
            switch page {
            case 0: Moves(on: on)
            case 1: Letters(on: on)
            default: Rows(on: on)
            }
        }
    }
}
