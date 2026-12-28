import SwiftUI

struct Checkbox: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack {
            Button(configuration.isOn ? "Untick" : "Tick") { configuration.isOn.toggle() }
            configuration.label
        }
    }
}

struct ToggleForms: View {
    @State private var on = false
    var body: some View {
        VStack(spacing: 20) {
            Toggle("Button", isOn: $on).toggleStyle(.button)
            Toggle("Symbol", systemImage: "star", isOn: $on).toggleStyle(.button)
            Toggle("Switch", isOn: $on).toggleStyle(SwitchToggleStyle(tint: .orange))
            Toggle("Box", isOn: $on).toggleStyle(Checkbox())
            Text(on ? "on" : "off")
        }
    }
}
