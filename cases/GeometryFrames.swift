import SwiftUI

struct Box: View {
    let name: String
    init(_ name: String) { self.name = name }
    var body: some View { Color.gray.accessibilityElement().accessibilityLabel(name) }
}

func text(_ rect: CGRect) -> String {
    [rect.minX, rect.minY, rect.width, rect.height].map { String(format: "%.2f", $0) }.joined(separator: " ")
}

struct Sizes: View {
    let name: String
    init(_ name: String) { self.name = name }
    var body: some View {
        GeometryReader { proxy in
            let _ = print("~\(name): \(text(proxy.frame(in: .global))) in outer: \(text(proxy.frame(in: .named("outer")))) safe: \(proxy.safeAreaInsets)")
            Box(name).frame(width: 12, height: 6)
        }
    }
}

struct GeometryFrames: View {
    @State private var page = 0
    @State private var wide = false

    var body: some View {
        VStack(spacing: 10) {
            Button("Next") { page += 1 }
            switch page {
            case 0:
                Sizes("alone")
                HStack { Box("left").frame(width: 50); Sizes("in a row"); Sizes("beside") }.frame(height: 60)
                Sizes("fixed").frame(width: 100, height: 40).padding(7)
                Sizes("limits").frame(maxWidth: 200, maxHeight: 30)
                Text("Behind this").padding(5).background(Sizes("behind"))
                Text("Over this").overlay(Sizes("over"))
            case 1:
                ScrollView {
                    VStack(spacing: 4) {
                        Sizes("scrolled")
                        Sizes("scrolled tall").frame(height: 90)
                        ForEach(0..<3) { Sizes("row \($0)").frame(height: 20) }
                    }
                }
                ScrollView(.horizontal) { HStack { Sizes("across"); Sizes("across wide").frame(width: 80) } }.frame(height: 40)
                Sizes("fixed size").fixedSize()
            case 2:
                GeometryReader { outer in
                    VStack(spacing: 0) {
                        GeometryReader { inner in
                            Box("half").frame(width: inner.size.width / 2, height: inner.size.height)
                        }.frame(height: outer.size.height / 4)
                        Box("rest")
                    }
                }
                GeometryReader { proxy in
                    Box("placed").frame(width: 40, height: 20).position(x: proxy.size.width / 2, y: proxy.size.height / 2)
                }.frame(height: 100)
                GeometryReader { _ in Text("One"); Box("two on top").frame(width: 30, height: 30) }.frame(height: 50)
                GeometryReader { _ in EmptyView() }.frame(height: 20).background(Box("empty"))
            default:
                Button("Wider") { wide.toggle() }
                VStack { Sizes("changes") }.frame(width: wide ? 300 : 200, height: 50)
                Sizes("safe").ignoresSafeArea()
            }
        }
        .coordinateSpace(name: "outer")
    }
}
