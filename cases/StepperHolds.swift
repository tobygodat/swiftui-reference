import SwiftUI

/// How a stepper repeats while a finger holds one of its buttons, in milliseconds since the first change. Needs real touches.
struct StepperHolds: View {
    @State private var count = 0
    @State private var start: ContinuousClock.Instant?

    var body: some View {
        VStack(spacing: 20) {
            Text("Steppers")
            Stepper("Count", value: $count) { print("editing \($0) at \(count)") }
        }
        .padding(.horizontal, 16)
        .onChange(of: count) {
            let now = ContinuousClock.now
            if start == nil { start = now }
            print("count \(count) after \(Int(((now - start!) / .milliseconds(1)).rounded()))")
        }
    }
}
