import SwiftUI

/// Whether a tab bar takes a background, set on the tab's content or on the whole TabView. Points are inside the bar's own glass.
struct TabTints: View {
    @State private var page = 0
    var body: some View {
        tabs.modifier(TabTint(page: page - 4))
    }
    private var tabs: some View {
        TabView {
            VStack(spacing: 20) {
                Button("Next") { page += 1 }
                Text("Page \(page)")
            }
            .modifier(TabTint(page: page))
            .tabItem { Label("First", systemImage: "star") }
            Text("Second").tabItem { Label("Other", systemImage: "heart") }
        }
    }
}

struct TabTint: ViewModifier {
    let page: Int
    func body(content: Content) -> some View {
        switch page {
        case 1: content.toolbarBackground(Color.red, for: .tabBar)
        case 2: content.toolbarBackground(Color.red, for: .tabBar).toolbarBackground(.visible, for: .tabBar)
        case 3: content.toolbarBackground(Color.red, for: .tabBar).toolbarBackground(.visible, for: .tabBar).toolbarColorScheme(.dark, for: .tabBar)
        case 4: content.toolbarBackground(.visible, for: .tabBar)
        default: content
        }
    }
}
