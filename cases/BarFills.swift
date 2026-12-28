import SwiftUI

/// Which of these color the bar before anything scrolls: a color alone, a color with `.visible`, `.hidden`, and a color scheme.
struct BarFills: View {
    @State private var page = 0
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Button("Next") { page += 1 }
                Text("Page \(page)")
                Color.gray.accessibilityElement().accessibilityLabel("Rest")
            }
            .navigationTitle("Bars")
            .navigationBarTitleDisplayMode(page % 2 == 0 ? .inline : .large)
            .modifier(BarLook(page: page))
        }
    }
}

struct BarLook: ViewModifier {
    let page: Int
    func body(content: Content) -> some View {
        switch page / 2 {
        case 0: content.toolbarBackground(Color.red, for: .navigationBar)
        case 1: content.toolbarBackground(Color.red, for: .navigationBar).toolbarBackground(.visible, for: .navigationBar)
        case 2: content.toolbarBackground(Color.red, for: .navigationBar).toolbarBackground(.visible, for: .navigationBar).toolbarColorScheme(.dark, for: .navigationBar)
        default: content.toolbarBackground(.hidden, for: .navigationBar)
        }
    }
}
