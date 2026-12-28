import SwiftUI

/// Stands still a part of the way, so that a recording can be made of a moment in the middle.
struct Hold: CustomAnimation {
    nonisolated(unsafe) static var part = 0.25

    func animate<V: VectorArithmetic>(value: V, time: TimeInterval, context: inout AnimationContext<V>) -> V? {
        Self.part >= 1 ? nil : value.scaled(by: Self.part)
    }
}

struct Digit: View {
    let name: String
    let on: Bool
    var transition: ContentTransition?
    var body: some View {
        Group {
            if let transition {
                Text(on ? "7" : "1").contentTransition(transition)
            } else {
                Text(on ? "7" : "1")
            }
        }
        .font(.system(size: 60, weight: .bold)).foregroundStyle(.black)
        .frame(width: 60, height: 80).background(.white)
        .accessibilityElement().accessibilityLabel(name)
    }
}

/// How a text changes halfway. The middle of a "1" is one upright line, so pixels above each other show where it is.
struct HeldDigits: View {
    @State private var on = false
    var body: some View {
        VStack(spacing: 4) {
            HStack {
                Button("Go") { Hold.part = 0.25; withAnimation(Animation(Hold())) { on.toggle() } }
                Button("Half") { Hold.part = 0.5 }
                Button("Most") { Hold.part = 0.9 }
                Button("End") { Hold.part = 1 }
            }
            HStack {
                Digit(name: "plain", on: on)
                Digit(name: "opacity", on: on, transition: .opacity)
                Digit(name: "interpolate", on: on, transition: .interpolate)
                Digit(name: "identity", on: on, transition: .identity)
            }
            HStack {
                Digit(name: "up", on: on, transition: .numericText())
                Digit(name: "down", on: on, transition: .numericText(countsDown: true))
                Digit(name: "value", on: on, transition: .numericText(value: on ? 7 : 1))
            }
        }.frame(maxWidth: .infinity, maxHeight: .infinity).background(.white)
    }
}
