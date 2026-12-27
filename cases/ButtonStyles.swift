import SwiftUI

struct Wide: ButtonStyle {
    var color = Color.blue
    @Environment(\.isEnabled) private var isEnabled
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 24)
            .padding(.vertical, 10)
            .background(isEnabled ? color : .gray, in: Capsule())
            .foregroundStyle(.white)
            .opacity(configuration.isPressed ? 0.5 : 1)
            .accessibilityHint(configuration.role == .destructive ? "Careful" : "Plain")
    }
}

struct Counted: ButtonStyle {
    @State private var seen = 7
    func makeBody(configuration: Configuration) -> some View {
        HStack { configuration.label; Spacer(); Text("\(seen)") }
    }
}

struct Twice: PrimitiveButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        VStack {
            configuration.label
            Button("Trigger") { configuration.trigger() }
        }
    }
}

extension ButtonStyle where Self == Wide { static var wide: Wide { Wide(color: .green) } }

struct ButtonStyles: View {
    @State private var count = 0

    var body: some View {
        VStack(spacing: 12) {
            Text("Count \(count)")
            Button("One") { count += 1 }.buttonStyle(Wide())
            Button("Two") { count += 2 }.buttonStyle(.wide).disabled(count > 2)
            Button("Three", role: .destructive) { count += 3 }.buttonStyle(Wide(color: .red))
            Button { count += 4 } label: { Label("Four", systemImage: "star") }.buttonStyle(Counted())
            VStack {
                Button("Five") { count += 5 }
                Button("Six") { count += 6 }.buttonStyle(.plain)
            }
            .buttonStyle(Counted())
            Button("Seven") { count += 7 }.buttonStyle(Twice())
        }
    }
}
