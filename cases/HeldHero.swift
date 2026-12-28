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

struct HeldHero: View {
    @Namespace private var space
    @State private var on = false
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Steps { on.toggle() }
            HStack(spacing: 0) {
                if !on { Box("small").matchedGeometryEffect(id: "card", in: space).frame(width: 40, height: 40) }
                Spacer()
            }.frame(height: 40)
            HStack(spacing: 0) {
                Spacer()
                if on { Box("large").matchedGeometryEffect(id: "card", in: space).frame(width: 120, height: 80) }
            }.frame(height: 80)
            HStack(spacing: 20) {
                Box("one").frame(width: 40, height: 30).matchedGeometryEffect(id: "one", in: space)
                Box("two").frame(width: 80, height: 30).matchedGeometryEffect(id: "two", in: space)
            }
            Box("follows").matchedGeometryEffect(id: on ? "two" : "one", in: space, isSource: false).frame(width: 10, height: 10)
            Box("follows place").frame(width: 10, height: 10)
                .matchedGeometryEffect(id: on ? "two" : "one", in: space, properties: .position, anchor: .bottomLeading, isSource: false)
            Box("follows size").matchedGeometryEffect(id: on ? "two" : "one", in: space, properties: .size, isSource: false).frame(width: 10, height: 10)
            Box("after").frame(width: 10, height: 10)
        }.frame(width: 300)
    }
}
