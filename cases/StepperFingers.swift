import SwiftUI

/// What a stepper does under a finger, on each half, at its limit, beside its buttons and in a form. Needs real touches.
struct StepperFingers: View {
    @State private var count = 1
    @State private var limited = 9
    @State private var own = 0
    @State private var isForm = false

    @ViewBuilder var steppers: some View {
        Stepper("Count", value: $count) { print("count editing \($0) at \(count)") }
        Stepper("Limited", value: $limited, in: 0...10) { print("limited editing \($0) at \(limited)") }
        Stepper("Own") { own += 5; print("up") } onDecrement: { own -= 1; print("down") } onEditingChanged: { print("own editing \($0)") }
    }

    var body: some View {
        VStack(spacing: 20) {
            Text("Steppers")
            Button("Form") { isForm = true }
            if isForm { Form { steppers } } else { steppers }
        }
        .padding(.horizontal, isForm ? 0 : 16)
        .onChange(of: count) { print("count \($0) to \($1)") }
        .onChange(of: limited) { print("limited \($0) to \($1)") }
    }
}
