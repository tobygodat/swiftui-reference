import SwiftUI

struct Leaf: View {
    let name: String
    @State private var count = 0
    var body: some View {
        VStack { Text("\(name) count \(count)"); Button("Add \(name)") { count += 1 } }
            .onAppear { print("appear \(name)") }.onDisappear { print("disappear \(name)") }
    }
}

struct PagedTabs: View {
    @State private var page = 1
    @State private var style = 0
    var body: some View {
        VStack(spacing: 0) {
            Text("page \(page) style \(style)")
            HStack { Button("Third") { page = 3 }; Button("First") { page = 1 }; Button("Style") { style += 1 } }
            switch style {
            case 0: pages.tabViewStyle(.page)
            case 1: pages.tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
            case 2: pages.tabViewStyle(.page(indexDisplayMode: .always)).indexViewStyle(PageIndexViewStyle(backgroundDisplayMode: .always))
            default: pages.tabViewStyle(.page).frame(height: 200)
            }
        }
        .onChange(of: page) { print("page \(page)") }
    }
    private var pages: some View {
        TabView(selection: $page) {
            Leaf(name: "one").tag(1)
            Leaf(name: "two").tabItem { Label("Two", systemImage: "star") }.tag(2)
            Leaf(name: "three").tag(3)
        }
    }
}
