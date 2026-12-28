import SwiftUI

/// The color of a menu's icon in the navigation bar when the icon sets an accent color, over a black and a white page.
struct BarMenuTint: View {
    @State private var kind = ""

    var body: some View {
        if kind.isEmpty {
            VStack { ForEach(["black", "white", "night", "untinted"], id: \.self) { name in Button("Show \(name)") { kind = name } } }
        } else {
            NavigationStack {
                (kind == "white" ? Color.white : Color.black).ignoresSafeArea()
                    .toolbar {
                        ToolbarItem(placement: .primaryAction) {
                            Menu { Button("Reset") {} } label: {
                                if kind == "untinted" {
                                    Image(systemName: "backward.end.fill")
                                } else {
                                    Image(systemName: "backward.end.fill").accentColor(.orange)
                                }
                            }
                        }
                    }
            }
            .preferredColorScheme(kind == "night" ? .dark : .light)
        }
    }
}
