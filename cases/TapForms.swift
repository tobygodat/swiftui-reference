import SwiftUI

/// Taps on views that are not controls. Each action prints, so the output shows who got the tap.
struct TapForms: View {
    @State private var last = "none"

    func got(_ name: String) { print(name); last = name }

    var body: some View {
        VStack(spacing: 12) {
            Text("Last \(last)")
            Text("Plain").onTapGesture { got("plain") }
            HStack { Image(systemName: "star"); Text("Row") }.onTapGesture { got("row") }
            VStack { Text("Card"); Button("Inner") { got("inner") }; Text("End") }
                .padding().background(Color.yellow).onTapGesture { got("card") }
            VStack { Text("Outer"); Text("Deep").onTapGesture { got("deep") } }.onTapGesture { got("outer") }
            Text("Twice").onTapGesture { got("first") }.onTapGesture { got("second") }
            Button("Button") { got("button") }.onTapGesture { got("gesture") }
            VStack { Button("Quiet") { got("quiet") } }.allowsHitTesting(false)
            Button { got("pair") } label: { Text("One"); Text("Two") }
            Button { got("shape") } label: { Circle().frame(width: 40, height: 40) }.accessibilityLabel("Dot")
            LabeledContent("Version", value: "1.2")
            LabeledContent("Custom") { Text("a"); Text("b") }
            VStack(spacing: 50) { Text("Far card"); Button("Far inner") { got("far inner") } }.onTapGesture { got("far card") }
            VStack(spacing: 50) { Text("Far outer"); Text("Far deep").onTapGesture { got("far deep") } }.onTapGesture { got("far outer") }
        }
    }
}
