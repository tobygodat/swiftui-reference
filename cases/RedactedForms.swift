import SwiftUI

struct Reasons: View {
    @Environment(\.redactionReasons) private var reasons
    var body: some View { Text(reasons.contains(.placeholder) ? "Placeholder" : "Real") }
}

struct RedactedForms: View {
    @State private var loading = true
    @State private var count = 0
    var body: some View {
        VStack(spacing: 12) {
            VStack {
                Text("Title of the story").font(.title)
                Text("Kept").unredacted()
                Image(systemName: "star").accessibilityLabel("Star")
                Button("Count \(count)") { count += 1 }
                Reasons()
            }
            .redacted(reason: loading ? .placeholder : [])
            Toggle("Loading", isOn: $loading)
        }
    }
}
