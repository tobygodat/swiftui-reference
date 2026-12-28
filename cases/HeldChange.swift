import SwiftUI

/// Runs one of Apple's animations on a clock that only moves when a button says so.
struct Clocked: CustomAnimation {
    nonisolated(unsafe) static var now = 0.0
    let base: Animation

    struct Start: AnimationStateKey { static var defaultValue: Double? { nil } }

    private func time<V: VectorArithmetic>(_ context: inout AnimationContext<V>) -> Double {
        let start = context.state[Start.self] ?? Self.now
        context.state[Start.self] = start
        return Self.now - start
    }
    func animate<V: VectorArithmetic>(value: V, time: TimeInterval, context: inout AnimationContext<V>) -> V? {
        let own = self.time(&context)
        return base.base.animate(value: value, time: own, context: &context)
    }
    func velocity<V: VectorArithmetic>(value: V, time: TimeInterval, context: AnimationContext<V>) -> V? {
        base.base.velocity(value: value, time: Self.now - (context.state[Start.self] ?? Self.now), context: context)
    }
    func shouldMerge<V: VectorArithmetic>(previous: Animation, value: V, time: TimeInterval, context: inout AnimationContext<V>) -> Bool {
        let own = self.time(&context), previous = (previous.base as? Clocked)?.base ?? previous
        let merges = base.base.shouldMerge(previous: previous, value: value, time: own, context: &context)
        print("~ merges \(merges)")
        return merges
    }
}

struct Follow: ViewModifier, Animatable {
    var animatableData: CGFloat
    func body(content: Content) -> some View { content.offset(x: animatableData) }
}

struct HeldChange: View {
    @State private var on = false
    private func go(_ name: String, _ animation: Animation?) -> some View {
        Button(name) { withAnimation(animation.map { Animation(Clocked(base: $0)) }) { on.toggle() } }
    }
    var body: some View {
        VStack {
            HStack {
                go("Linear", .linear(duration: 1))
                go("Ease", .easeInOut(duration: 0.5))
                go("Smooth", .smooth(duration: 1))
            }
            HStack {
                go("Bouncy", .bouncy(duration: 0.6))
                go("Physics", .interpolatingSpring(stiffness: 50, damping: 8))
                go("None", nil)
            }
            Button("Wait") { Clocked.now += 0.1 }
            Color.gray.frame(width: 20, height: 20).accessibilityElement().accessibilityLabel("box")
                .modifier(Follow(animatableData: on ? 300 : 0)).frame(width: 320, alignment: .leading)
        }
    }
}
