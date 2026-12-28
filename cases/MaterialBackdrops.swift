import SwiftUI
import UIKit

extension View {
    func called(_ name: String) -> some View { accessibilityElement().accessibilityLabel(name) }
}

/// What each material looks like over other plain colors than white, black and blue, and over a color that changes from top to bottom.
struct MaterialBackdrops: View {
    static let colors: [Color] = [
        Color(red: 0.25, green: 0.25, blue: 0.25), Color(red: 0.5, green: 0.5, blue: 0.5), Color(red: 0.75, green: 0.75, blue: 0.75),
        Color(red: 1, green: 0, blue: 0), Color(red: 0, green: 1, blue: 0), Color(red: 1, green: 0.6, blue: 0.2),
    ]
    @State private var page = 0

    var body: some View {
        ZStack {
            back.ignoresSafeArea()
            VStack(spacing: 14) {
                Button("Next") { page += 1 }
                Button("Dark") {
                    for case let scene as UIWindowScene in UIApplication.shared.connectedScenes {
                        for window in scene.windows { window.overrideUserInterfaceStyle = .dark }
                    }
                }
                Rectangle().fill(.ultraThinMaterial).frame(width: 300, height: 90).called("ultra thin")
                Rectangle().fill(.thinMaterial).frame(width: 300, height: 90).called("thin")
                Rectangle().fill(.regularMaterial).frame(width: 300, height: 90).called("regular")
                Rectangle().fill(.thickMaterial).frame(width: 300, height: 90).called("thick")
                Rectangle().fill(.bar).frame(width: 300, height: 90).called("bar")
            }
        }
    }

    @ViewBuilder private var back: some View {
        if page < Self.colors.count { Self.colors[page] } else {
            LinearGradient(colors: [.white, .black], startPoint: .top, endPoint: .bottom)
        }
    }
}
