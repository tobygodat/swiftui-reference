import SwiftUI

/// Runs Apple's animations by hand at fixed times, so that nothing depends on when frames are drawn.
let curves: [(String, Animation)] = [
    ("default", .default), ("linear", .linear), ("easeIn", .easeIn), ("easeOut", .easeOut), ("easeInOut", .easeInOut),
    ("linear 1", .linear(duration: 1)), ("easeIn 1", .easeIn(duration: 1)), ("easeOut 1", .easeOut(duration: 1)),
    ("easeInOut 1", .easeInOut(duration: 1)), ("curve", .timingCurve(0.2, 0.8, 0.4, 1.2, duration: 1)),
    ("curve default", .timingCurve(0.1, 0.9, 0.2, 1)), ("linear 0", .linear(duration: 0)),
    ("unit curve", .timingCurve(.circularEaseIn, duration: 1)),
    ("spring", .spring), ("spring()", .spring()), ("spring response", .spring(response: 0.4, dampingFraction: 0.5)),
    ("spring over", .spring(response: 0.5, dampingFraction: 1.5)), ("spring bounce", .spring(duration: 0.6, bounce: 0.4)),
    ("spring undamped", .spring(response: 0.5, dampingFraction: 0)),
    ("smooth", .smooth), ("snappy", .snappy), ("bouncy", .bouncy), ("bouncy extra", .bouncy(duration: 0.8, extraBounce: 0.1)),
    ("interactive", .interactiveSpring), ("interactive()", .interactiveSpring()), ("interpolating", .interpolatingSpring),
    ("interpolating stiff", .interpolatingSpring(stiffness: 170, damping: 15)),
    ("interpolating mass", .interpolatingSpring(mass: 2, stiffness: 100, damping: 10, initialVelocity: 5)),
    ("delay", .linear(duration: 0.4).delay(0.3)), ("speed", .linear(duration: 1).speed(2)),
    ("delay speed", .linear(duration: 0.4).delay(0.4).speed(2)), ("speed delay", .linear(duration: 0.8).speed(2).delay(0.4)),
    ("repeat 3", .linear(duration: 0.4).repeatCount(3)), ("repeat 2", .linear(duration: 0.4).repeatCount(2)),
    ("repeat 3 forward", .linear(duration: 0.4).repeatCount(3, autoreverses: false)),
    ("repeat 0", .linear(duration: 0.4).repeatCount(0)),
    ("forever", .linear(duration: 0.4).repeatForever()), ("forever forward", .linear(duration: 0.4).repeatForever(autoreverses: false)),
    ("ease forever", .easeInOut(duration: 0.4).repeatForever()), ("spring repeat", .spring(duration: 0.4).repeatCount(2)),
    ("delay repeat", .linear(duration: 0.4).delay(0.2).repeatCount(2, autoreverses: false)),
    ("repeat delay", .linear(duration: 0.4).repeatCount(2, autoreverses: false).delay(0.2)),
]

struct Curves: CustomAnimation {
    nonisolated(unsafe) static var done = false

    func animate<V: VectorArithmetic>(value: V, time: TimeInterval, context: inout AnimationContext<V>) -> V? {
        guard !Self.done else { return nil }
        Self.done = true
        for (name, curve) in curves {
            var running = context
            var values: [String] = [], logical = "never", removed = "never"
            for frame in 0...400 {
                let time = Double(frame) / 100
                guard let now = curve.base.animate(value: value, time: time, context: &running) else {
                    removed = String(format: "%.2f", time)
                    break
                }
                if logical == "never", running.isLogicallyComplete { logical = String(format: "%.2f", time) }
                guard [0, 5, 10, 15, 20, 25, 30, 40, 50, 60, 75, 90, 100, 130].contains(frame) else { continue }
                // The part of the way: 1 is the end, above it the animation overshoots.
                let part = ((now + value).magnitudeSquared - now.magnitudeSquared - value.magnitudeSquared) / 2 / value.magnitudeSquared
                values.append(String(format: "%d:%.4f", frame * 10, part))
            }
            print("\(name) | \(values.joined(separator: " ")) | logical \(logical) | removed \(removed)")
        }
        return nil
    }
}

struct Meter: ViewModifier, Animatable {
    var animatableData: CGFloat
    func body(content: Content) -> some View { content.opacity(animatableData / 100) }
}

struct CurveValues: View {
    @State private var on = false
    var body: some View {
        VStack {
            Button("Go") { withAnimation(Animation(Curves())) { on = true } }
            Text("on \(on)").modifier(Meter(animatableData: on ? 100 : 50))
        }
    }
}
