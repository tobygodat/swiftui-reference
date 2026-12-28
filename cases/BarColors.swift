import SwiftUI
import UIKit

/// The backgrounds of a tab bar and of tool bar buttons, in light and dark, over a plain page.
struct BarColors: View {
    @State private var blue = false

    var body: some View {
        TabView {
            NavigationStack {
                ZStack {
                    (blue ? Color(red: 0.2, green: 0.5, blue: 0.8) : Color.clear).ignoresSafeArea()
                    VStack(spacing: 30) {
                        Button("Blue") { blue = true }
                        Button("Dark") {
                            for case let scene as UIWindowScene in UIApplication.shared.connectedScenes {
                                for window in scene.windows { window.overrideUserInterfaceStyle = .dark }
                            }
                        }
                    }
                }
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) { Button("Lead") { } }
                    ToolbarItem(placement: .confirmationAction) { Button("Done") { } }
                }
            }
            .tabItem { Label("Home", systemImage: "house") }
            Text("Other").tabItem { Label("Search", systemImage: "star") }
        }
    }
}
