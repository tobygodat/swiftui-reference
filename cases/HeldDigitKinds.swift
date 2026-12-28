import SwiftUI

/// Stands still a quarter of the way, so that a recording can be made of a moment in the middle.
struct Hold: CustomAnimation {
    func animate<V: VectorArithmetic>(value: V, time: TimeInterval, context: inout AnimationContext<V>) -> V? { value.scaled(by: 0.25) }
}

/// A digit a quarter of the way from 1 to 7. The digit finishes its change by itself after some seconds, so every pixel gets a new
/// digit and a new change, and is followed by the pixel at `0 -12`, which is white once the change is over.
struct HeldDigitKinds: View {
    @State private var kind = "plain"
    @State private var on = false
    @State private var count = 0
    var body: some View {
        VStack(spacing: 20) {
            HStack { ForEach(["up", "down", "plain", "interpolate", "opacity"], id: \.self) { name in Button(name) { kind = name; on = false; count += 1 } } }
            HStack {
                Button("Go") { withAnimation(Animation(Hold())) { on = true } }
                Button("Seven") { on = true; count += 1 }
            }
            digit.id(count)
                .font(.system(size: 60, weight: .bold).monospacedDigit()).foregroundStyle(.black)
                .frame(width: 60, height: 120).background(.white)
                .accessibilityElement().accessibilityLabel("digit")
        }.frame(maxWidth: .infinity, maxHeight: .infinity).background(.white)
    }

    @ViewBuilder private var digit: some View {
        let text = Text(on ? "7" : "1")
        switch kind {
        case "up": text.contentTransition(.numericText())
        case "down": text.contentTransition(.numericText(countsDown: true))
        case "interpolate": text.contentTransition(.interpolate)
        case "opacity": text.contentTransition(.opacity)
        default: text
        }
    }
}
