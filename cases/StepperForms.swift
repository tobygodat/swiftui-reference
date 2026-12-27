import SwiftUI

struct Box: View {
    let name: String
    init(_ name: String) { self.name = name }
    var body: some View { Color.gray.accessibilityElement().accessibilityLabel(name) }
}

struct StepperForms: View {
    @State private var plain = 1
    @State private var ranged = 9
    @State private var stepped = 3
    @State private var amount = 0.5
    @State private var own = 0
    @State private var page = 0

    var body: some View {
        VStack(spacing: 12) {
            Button("Next") { page += 1 }
            switch page {
            case 0:
                Text("\(plain) \(ranged) \(stepped) \(amount) \(own)")
                Stepper("Plain", value: $plain).background(Box("a plain"))
                Stepper("Ranged", value: $ranged, in: 0...10).background(Box("b ranged"))
                Stepper("Stepped", value: $stepped, in: 0...10, step: 4)
                Stepper("Amount", value: $amount, in: 0...1, step: 0.25)
                Stepper("Own") { own += 5; print("up") } onDecrement: { own -= 1; print("down") } onEditingChanged: { print("own editing \($0)") }
                Stepper("Only up", onIncrement: { own += 100 }, onDecrement: nil)
                Stepper(value: $plain, in: 0...3) { VStack(alignment: .leading) { Text("Two"); Text("lines").font(.caption) } }.background(Box("c label"))
            default:
                Stepper("Hidden", value: $plain).labelsHidden().background(Box("d hidden label"))
                Stepper("Ideal", value: $plain).fixedSize().background(Box("e ideal"))
                Stepper("Off", value: $plain).disabled(true).background(Box("f off"))
                Stepper("A long label that needs more than one line beside it", value: $plain).background(Box("g long"))
            }
        }
        .padding()
    }
}
