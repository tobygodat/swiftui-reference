import SwiftUI

/// What a slider does under a finger: on its knob, on its track, past its end, up and down, in steps and in a scroll view. Needs real touches.
struct SliderFingers: View {
    @State private var level = 0.5
    @State private var steps = 5.0
    @State private var page = 0

    func number(_ value: Double) -> String { String(format: "%.3f", value) }
    var levels: some View {
        Slider(value: $level) { Text("Level") } onEditingChanged: { print("level editing \($0) at", number(level)) }.frame(width: 300)
    }

    var body: some View {
        VStack(spacing: 20) {
            Text("Sliders")
            Button("Next") { page += 1 }
            Button("Middle") { level = 0.5; steps = 5 }
            switch page {
            case 0:
                levels
                Text("Level \(number(level))")
            case 1:
                Slider(value: $steps, in: 0...10, step: 1) { Text("Steps") } onEditingChanged: { print("steps editing \($0) at \(steps)") }.frame(width: 300)
                    .onChange(of: steps) { print("steps \($0) to \($1)") }
            case 2:
                levels.disabled(true)
            default:
                ScrollView {
                    VStack(spacing: 0) {
                        Color.yellow.frame(height: 150)
                        levels.frame(height: 60)
                        Color.green.frame(height: 150)
                    }
                }
                .frame(height: 300)
                .onScrollGeometryChange(for: Bool.self) { $0.contentOffset.y > 5 } action: { print("scrolled \($1)") }
            }
        }
    }
}
