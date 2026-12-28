import SwiftUI

/// Glass over plain colors: whether it changes a view's size, and which colors it has.
struct GlassFrames: View {
    @State private var page = 0

    @ViewBuilder private var views: some View {
        Text("Plain").glassEffect()
        Text("Padded").padding().glassEffect()
        Text("Rounded").padding().glassEffect(.regular, in: .rect(cornerRadius: 12))
        Text("Tinted").padding().glassEffect(.regular.tint(.red))
        Text("Clear").padding().glassEffect(.clear)
        Text("None").padding().glassEffect(.identity)
        GlassEffectContainer(spacing: 12) {
            HStack(spacing: 12) {
                Text("One").padding().glassEffect()
                Text("Two").padding().glassEffect()
            }
        }
        Button("Glass") {}.buttonStyle(.glass)
        Button("Prominent") {}.buttonStyle(.glassProminent)
    }

    var body: some View {
        ZStack {
            [Color.white, .blue, .black][page].ignoresSafeArea()
            VStack(spacing: 16) {
                Button("Next") { page += 1 }
                views
            }
        }
    }
}
