import SwiftUI
import UIKit

/// The backgrounds of a tab bar and of tool bar buttons, in light and dark, over a plain page.
struct BarColors: View {
    var body: some View {
        TabView {
            NavigationStack {
                Button("Dark") {
                    for case let scene as UIWindowScene in UIApplication.shared.connectedScenes {
                        for window in scene.windows { window.overrideUserInterfaceStyle = .dark }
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
