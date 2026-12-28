import SwiftUI

struct Box: View {
    let name: String
    init(_ name: String) { self.name = name }
    var body: some View { Color.gray.accessibilityElement().accessibilityLabel(name) }
}

struct InsetFrames: View {
    @State private var page = 0
    var body: some View {
        VStack(spacing: 20) {
            Button("Next") { page += 1 }
            switch page {
            case 0:
                Box("a content").safeAreaInset(edge: .bottom) { Box("a bar").frame(height: 50) }
            case 1:
                Box("b content")
                    .safeAreaInset(edge: .top, spacing: 0) { Box("b bar").frame(height: 40) }
                    .safeAreaInset(edge: .bottom, alignment: .trailing, spacing: 10) { Box("b corner").frame(width: 80, height: 50) }
            case 2:
                ScrollView { VStack(spacing: 0) { ForEach(0..<4) { Box("c \($0)").frame(height: 60) } } }
                    .safeAreaInset(edge: .top) { Box("c bar").frame(height: 44) }
            case 3:
                Box("d content").frame(height: 100).safeAreaInset(edge: .leading) { Box("d side").frame(width: 60) }
                Box("e content").frame(width: 200, height: 100).safeAreaInset(edge: .bottom) { Box("e bar").frame(height: 30) }
                Box("f padded").safeAreaPadding(.horizontal, 20).frame(height: 60)
                Box("g padded").safeAreaPadding(10).frame(height: 60)
            default:
                NavigationStack {
                    List { Text("Row"); Text("Second") }
                        .navigationTitle("Title").navigationBarTitleDisplayMode(.inline)
                        .safeAreaInset(edge: .top) { Box("h bar").frame(height: 44) }
                        .safeAreaInset(edge: .bottom) { Box("h bottom").frame(height: 44) }
                }
            }
        }
    }
}
