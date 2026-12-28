import SwiftUI

/// A style that ignores whether its button is enabled.
struct Filled: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.padding(8).background(Color.blue).foregroundStyle(Color.white)
    }
}

/// A style that sets no color at all.
struct Bare: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { configuration.label.padding(8).background(Color.yellow) }
}

/// A style that starts the action itself.
struct Primitive: PrimitiveButtonStyle {
    func makeBody(configuration: Configuration) -> some View { configuration.label.padding(8).background(Color.blue).foregroundStyle(Color.white) }
}

/// What iOS does to the colors of controls that are off. `On` and `Off` pairs have the same views.
struct DisabledStyles: View {
    @State private var on = true
    @State private var dark = false
    @State private var note = "Words"

    private func filled(_ name: String) -> some View { Text(name).padding(8).background(Color.blue).foregroundStyle(Color.white) }

    @ViewBuilder private func views(_ end: String) -> some View {
        Button("Custom \(end)") {}.buttonStyle(Filled())
        Button("Bare \(end)") {}.buttonStyle(Bare())
        Button("Own \(end)") {}.buttonStyle(Primitive())
        Button {} label: { filled("Default \(end)") }
        Button {} label: { filled("Plain \(end)") }.buttonStyle(.plain)
        Button {} label: { filled("Borderless \(end)") }.buttonStyle(.borderless)
        Button("Tinted \(end)") {}
        Button("Black \(end)") {}.buttonStyle(.plain)
        Button("Delete \(end)", role: .destructive) {}
        filled("Tapped \(end)").onTapGesture {}
        Text("Text \(end)")
        Toggle("Switch \(end)", isOn: $on)
        TextField("Field \(end)", text: $note)
    }

    var body: some View {
        VStack(spacing: 4) {
            Button("Dark") { dark = true }
            HStack(spacing: 10) {
                VStack(spacing: 8) { views("on") }
                VStack(spacing: 8) { views("off") }.disabled(true)
            }
        }
        .padding()
        .preferredColorScheme(dark ? .dark : .light)
    }
}
