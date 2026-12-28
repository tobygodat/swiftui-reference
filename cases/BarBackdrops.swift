import SwiftUI
import UIKit

/// What the glass of a tab bar and of tool bar buttons looks like over other colors, and over a color that changes across the screen.
struct BarBackdrops: View {
    static let colors: [(String, Double, Double, Double)] = [
        ("gray 25", 0.25, 0.25, 0.25), ("gray 50", 0.5, 0.5, 0.5), ("gray 75", 0.75, 0.75, 0.75), ("black", 0, 0, 0),
        ("white", 1, 1, 1), ("red", 1, 0, 0), ("green", 0, 1, 0), ("blue", 0, 0, 1), ("orange", 1, 0.6, 0.2),
        ("pale", 0.9, 0.85, 0.95), ("deep", 0.1, 0.2, 0.15), ("teal", 0.2, 0.6, 0.6), ("plum", 0.5, 0.2, 0.5),
    ]
    @State private var page = 0

    var body: some View {
        TabView {
            NavigationStack {
                ZStack {
                    back.ignoresSafeArea()
                    VStack(spacing: 30) {
                        Button("Next") { page += 1 }
                        Button("Dark") {
                            for case let scene as UIWindowScene in UIApplication.shared.connectedScenes {
                                for window in scene.windows { window.overrideUserInterfaceStyle = .dark }
                            }
                        }
                    }
                }
                .toolbar { ToolbarItem(placement: .topBarLeading) { Button("Lead") { } } }
            }
            .tabItem { Label("Home", systemImage: "house") }
            Text("Other").tabItem { Label("Search", systemImage: "star") }
        }
    }

    @ViewBuilder private var back: some View {
        if page < Self.colors.count {
            let color = Self.colors[page]
            Color(red: color.1, green: color.2, blue: color.3)
        } else {
            LinearGradient(colors: [Color(red: 1, green: 0, blue: 0), Color(red: 0, green: 0, blue: 1)], startPoint: .leading, endPoint: .trailing)
        }
    }
}
