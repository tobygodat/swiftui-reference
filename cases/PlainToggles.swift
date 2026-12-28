import SwiftUI

@MainActor final class Settings: ObservableObject {
    var plain = true { didSet { print("plain is \(plain)") } }
    @Published var announced = true { didSet { print("announced is \(announced)") } }
}

struct Switches: View {
    @EnvironmentObject private var settings: Settings
    var body: some View {
        let _ = print("switches read \(settings.plain) \(settings.announced)")
        Toggle("Plain", isOn: $settings.plain)
        Toggle("Announced", isOn: $settings.announced)
    }
}

struct Reader: View {
    @EnvironmentObject private var settings: Settings
    var body: some View { Text("Reads \(settings.plain) \(settings.announced)") }
}

/// What a toggle shows after a tap when its value is a property of an ObservableObject that isn't @Published.
struct PlainToggles: View {
    @StateObject private var settings = Settings()
    @State private var isList = false
    @State private var turn = 0
    var body: some View {
        VStack(spacing: 20) {
            Button("List") { isList = true }
            Button("Turn") { turn += 1 }
            Text("Turn \(turn)")
            if isList {
                List { Switches(); Reader() }
            } else {
                Switches()
                Reader()
            }
        }
        .padding(.horizontal, isList ? 0 : 16)
        .environmentObject(settings)
    }
}
