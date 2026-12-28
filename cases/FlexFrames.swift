import SwiftUI

struct Box: View {
    let name: String
    let color: Color
    init(_ name: String, _ color: Color = .gray) { self.name = name; self.color = color }
    var body: some View { color.accessibilityElement().accessibilityLabel(name) }
}

/// What a flexible frame offers the view inside it when a scroll view proposes no length.
struct FlexFrames: View {
    var body: some View {
        VStack(spacing: 10) {
            ScrollView {
                VStack(spacing: 10) {
                    Box("a in", .red).frame(minHeight: 60).background(Box("a out"))
                    GeometryReader { proxy in Text("height \(Int(proxy.size.height))") }.frame(minHeight: 60).background(Box("b out"))
                    Box("c in", .red).frame(maxHeight: 60).background(Box("c out"))
                    Box("d in", .red).frame(minHeight: 60, maxHeight: 90).background(Box("d out"))
                    Text("one line").frame(minHeight: 60).background(Box("e out"))
                    Box("f in", .red).frame(minHeight: 60, idealHeight: 75, maxHeight: 90).background(Box("f out"))
                    Box("g in", .red).frame(minHeight: 5).background(Box("g out"))
                    Box("h in", .red).frame(maxHeight: .infinity).background(Box("h out"))
                }
            }.frame(height: 560)
            ScrollView(.horizontal) {
                HStack(spacing: 10) {
                    Text("several words in one line").frame(minWidth: 60).background(Box("i out"))
                    Box("j in", .red).frame(minWidth: 60).background(Box("j out"))
                    Box("k in", .red).frame(maxWidth: 60).background(Box("k out"))
                }
            }.frame(height: 60)
        }
    }
}
