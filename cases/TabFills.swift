import SwiftUI

/// Which of these color the tab bar and the bottom bar, and how a navigation bar looks that is made visible without a color of its own.
struct TabFills: View {
    @State private var page = 0
    var body: some View {
        TabView {
            NavigationStack {
                VStack(spacing: 20) {
                    Button("Next") { page += 1 }
                    Text("Page \(page)")
                    Color.gray.accessibilityElement().accessibilityLabel("Rest")
                }
                .navigationTitle("Tabs")
                .navigationBarTitleDisplayMode(.inline)
                .modifier(TabLook(page: page))
            }
            .tabItem { Label("First", systemImage: "star") }
            Text("Second").tabItem { Label("Other", systemImage: "heart") }
        }
    }
}

struct TabLook: ViewModifier {
    let page: Int
    func body(content: Content) -> some View {
        switch page {
        case 0: content
        case 1: content.toolbarBackground(Color.red, for: .tabBar)
        case 2: content.toolbarBackground(Color.red, for: .tabBar).toolbarBackground(.visible, for: .tabBar)
        case 3: content.toolbarBackground(Color.red, for: .tabBar).toolbarBackground(.visible, for: .tabBar).toolbarColorScheme(.dark, for: .tabBar)
        case 4: content.toolbarBackground(.hidden, for: .tabBar)
        case 5: content.toolbarBackground(.visible, for: .navigationBar)
        case 6: content.toolbarBackground(.visible, for: .navigationBar).toolbarColorScheme(.dark, for: .navigationBar)
        default: content.toolbarBackground(Color.red, for: .navigationBar).toolbarBackground(Color.green, for: .navigationBar).toolbarBackground(.visible, for: .navigationBar)
        }
    }
}
