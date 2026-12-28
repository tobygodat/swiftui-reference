import SwiftUI

/// Where `defaultScrollAnchor` puts a scroll view: at first, when its content grows or shrinks, and with content shorter than it.
struct Rows: View {
    let count: Int, isLazy: Bool
    var body: some View {
        let rows = ForEach(0..<count, id: \.self) { Text("r\($0)").frame(height: 40) }
        Group {
            if isLazy { LazyVStack(spacing: 0) { rows } } else { VStack(spacing: 0) { rows } }
        }
        .onGeometryChange(for: String.self) { proxy in
            let box = proxy.frame(in: .scrollView)
            return String(format: "%.1f %.1f", box.minY, box.height)
        } action: { print("~content: \($0)") }
    }
}

struct ScrollAnchors: View {
    @State private var page = 0
    @State private var count = 40
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button("Next") { (page, count) = (page + 1, 40) }
                Button("More") { count += 5 }
                Button("Few") { count = 2 }
            }.frame(height: 40)
            Group {
                switch page {
                case 0: ScrollView { Rows(count: count, isLazy: false) }.defaultScrollAnchor(.bottom)
                case 1: ScrollView { Rows(count: count, isLazy: true) }.defaultScrollAnchor(.bottom)
                case 2: ScrollView { Rows(count: count, isLazy: false) }.defaultScrollAnchor(.bottom).defaultScrollAnchor(.top, for: .alignment)
                case 3: ScrollView { Rows(count: count, isLazy: false) }.defaultScrollAnchor(.top, for: .alignment).defaultScrollAnchor(.bottom)
                case 4: ScrollView { Rows(count: count, isLazy: false) }.defaultScrollAnchor(.center, for: .initialOffset)
                case 5: ScrollView { Rows(count: count, isLazy: false) }.defaultScrollAnchor(.bottom, for: .sizeChanges)
                default: ScrollView { Rows(count: count, isLazy: false) }.defaultScrollAnchor(.center)
                }
            }
            .id(page)
            .frame(height: 400)
        }
    }
}
