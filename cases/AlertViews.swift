import SwiftUI

/// Which parts of an alert's message show when it is more than one plain text.
struct AlertViews: View {
    @State private var stack = false
    @State private var pair = false
    @State private var picture = false
    @State private var joined = false

    var body: some View {
        VStack(spacing: 20) {
            Button("Stack") { stack = true }
                .alert("Error", isPresented: $stack) { Button("OK") {} } message: { VStack(alignment: .leading, spacing: 8) { Text("First"); Text("Second").font(.caption) } }
            Button("Pair") { pair = true }
                .alert("Error", isPresented: $pair) { Button("OK") {} } message: { Text("First"); Text("Second").font(.caption) }
            Button("Picture") { picture = true }
                .alert("Error", isPresented: $picture) { Button("OK") {} } message: { Label("First", systemImage: "star") }
            Button("Joined") { joined = true }
                .alert("Error", isPresented: $joined) { Button("OK") {} } message: { Text("First\nSecond").padding() }
        }
    }
}
