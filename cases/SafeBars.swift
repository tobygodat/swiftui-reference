import SwiftUI

struct Box: View {
    let name: String
    init(_ name: String) { self.name = name }
    var body: some View { Color.gray.accessibilityElement().accessibilityLabel(name) }
}

struct SafeBars: View {
    @State private var page = 0
    var body: some View {
        switch page {
        case 0:
            ScrollView { VStack(spacing: 0) { ForEach(0..<20, id: \.self) { Box("row \($0)").frame(height: 60) } } }
                .safeAreaBar(edge: .bottom, spacing: 0) { next.frame(height: 50).frame(maxWidth: .infinity).background(Box("bottom bar")) }
                .safeAreaBar(edge: .top) { Text("Top").frame(height: 40).background(Box("top bar")) }
        case 1:
            Box("content").safeAreaBar(edge: .bottom, alignment: .trailing, spacing: 12) { next.frame(width: 90, height: 50).background(Box("trailing bar")) }
        case 2:
            Box("content").safeAreaBar(edge: .leading) { next.frame(width: 60).background(Box("side bar")) }
        default:
            List { ForEach(0..<30, id: \.self) { Text("Line \($0)") }; Text("Guide").alignmentGuide(.listRowSeparatorLeading) { _ in 40 }.alignmentGuide(.listRowSeparatorTrailing) { $0.width - 30 } }
                .safeAreaBar(edge: .bottom) { next.frame(height: 50).background(Box("list bar")) }
        }
    }
    private var next: some View { Button("Next") { page += 1 } }
}
