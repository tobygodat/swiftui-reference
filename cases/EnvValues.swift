import SwiftUI
private struct LevelKey: EnvironmentKey { static let defaultValue = 0 }
extension EnvironmentValues { var level: Int { get { self[LevelKey.self] } set { self[LevelKey.self] = newValue } } }

struct Show: View {
    let place: String
    @Environment(\.level) private var level
    @Environment(\.colorScheme) private var scheme
    @Environment(\.isEnabled) private var enabled
    @Environment(\.lineLimit) private var lines
    @Environment(\.presentationMode) private var mode
    @Environment(\.isPresented) private var presented
    var body: some View {
        Text("\(place) \(level) \(scheme == .dark ? "dark" : "light") \(enabled) \(lines.map(String.init) ?? "nil") \(mode.wrappedValue.isPresented) \(presented)")
    }
}

struct EnvValues: View {
    @State private var dark = false
    @State private var level = 1
    @State private var note = "none"
    @Environment(\.dismiss) private var dismiss
    @Environment(\.level) private var own
    @Environment(\.horizontalSizeClass) private var width
    @Environment(\.verticalSizeClass) private var height
    @Environment(\.layoutDirection) private var direction
    @Environment(\.scenePhase) private var phase
    @Environment(\.dynamicTypeSize) private var size
    @Environment(\.displayScale) private var scale

    var body: some View {
        VStack {
            Show(place: "plain")
            Show(place: "set").environment(\.level, level)
            Show(place: "inner wins").environment(\.level, 5).environment(\.level, 6)
            Show(place: "transform").transformEnvironment(\.level) { $0 += 10 }.environment(\.level, 7)
            VStack { Show(place: "disabled").disabled(false) }.disabled(true)
            Show(place: "scheme").environment(\.colorScheme, .dark)
            Show(place: "lines").lineLimit(2)
            Text("own \(own) \(width == .compact) \(height == .regular) \(direction == .leftToRight) \(phase == .active) \(size == .large) \(scale)")
            Text("Note \(note)")
            Button("Dark") { dark.toggle() }
            Button("Next") { level += 1 }
            Button("Read") { note = "\(own)"; dismiss() }
        }
        .environment(\.level, level * 100)
        .preferredColorScheme(dark ? .dark : nil)
    }
}
