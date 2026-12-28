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

struct Shift: ViewModifier {
    let x: CGFloat
    func body(content: Content) -> some View { content.offset(x: x) }
}

struct Sample: Identifiable {
    let id: String
    let transition: AnyTransition
    @MainActor static let all = [
        Sample(id: "opacity", transition: .opacity), Sample(id: "leading", transition: .move(edge: .leading)),
        Sample(id: "top", transition: .move(edge: .top)), Sample(id: "slide", transition: .slide),
        Sample(id: "scale", transition: .scale), Sample(id: "scale half", transition: .scale(scale: 0.5, anchor: .topLeading)),
        Sample(id: "offset", transition: .offset(x: 40, y: 10)), Sample(id: "push", transition: .push(from: .leading)),
        Sample(id: "identity", transition: .identity),
        Sample(id: "asymmetric", transition: .asymmetric(insertion: .move(edge: .leading), removal: .offset(x: 80))),
        Sample(id: "combined", transition: .scale.combined(with: .move(edge: .trailing))),
        Sample(id: "modifier", transition: .modifier(active: Shift(x: 60), identity: Shift(x: 0))),
    ]
}

struct HeldTransitions: View {
    @State private var on = false
    var body: some View {
        VStack(spacing: 4) {
            Steps { on.toggle() }
            Text("on \(on)")
            ForEach(Sample.all) { sample in
                ZStack(alignment: .leading) {
                    Color.clear
                    if on {
                        Box(sample.id).frame(width: 60, height: 20).transition(sample.transition)
                            .onAppear { print("~ \(sample.id) appears") }.onDisappear { print("~ \(sample.id) disappears") }
                    }
                }.frame(width: 200, height: 24)
            }
            VStack(spacing: 4) {
                Box("above").frame(width: 60, height: 20)
                if on { Box("plain").frame(width: 60, height: 20) }
                Box("below").frame(width: 60, height: 20)
            }
            if on { Text("swapped one") } else { Text("swapped two") }
        }
    }
}
