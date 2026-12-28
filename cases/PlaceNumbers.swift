import SwiftUI

struct Frame: View {
    let name: String
    init(_ name: String) { self.name = name }
    var body: some View {
        Color.clear.onGeometryChange(for: String.self) { proxy in
            let box = proxy.frame(in: .global)
            return [box.minX, box.minY, box.width, box.height].map { String(format: "%.2f", $0) }.joined(separator: " ")
        } action: { print("~\(name): \($0)") }
    }
}

struct Spots: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize { CGSize(width: 300, height: 200) }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for (view, anchor) in zip(subviews, [UnitPoint.topLeading, .top, .bottomTrailing, UnitPoint(x: 0.25, y: 2)]) {
            view.place(at: CGPoint(x: bounds.midX, y: bounds.midY), anchor: anchor, proposal: .unspecified)
        }
    }
}

/// Where names that move or size views put them, by the frames of the views.
struct PlaceNumbers: View {
    @State private var page = 0
    var body: some View {
        VStack(spacing: 0) {
            Button("Next") { page += 1 }.frame(height: 40)
            switch page {
            case 0:
                Spots { ForEach(0..<4, id: \.self) { i in Color.red.frame(width: 60, height: 20).background(Frame("spot \(i)")) } }
            case 1:
                VStack(spacing: 60) {
                    Color.red.frame(width: 80, height: 20).background(Frame("center")).scaleEffect(2, anchor: .center)
                    Color.red.frame(width: 80, height: 20).background(Frame("top")).scaleEffect(2, anchor: .top)
                    Color.red.frame(width: 80, height: 20).background(Frame("bottom")).scaleEffect(x: 1, y: 2, anchor: .bottom)
                    Color.red.frame(width: 80, height: 20).background(Frame("effect")).visualEffect { view, proxy in view.offset(x: proxy.size.width / 2).scaleEffect(0.5, anchor: .leading) }
                    Color.red.frame(width: 80, height: 20).background(Frame("turned")).rotationEffect(Angle(degrees: 90), anchor: .topLeading)
                }
            case 2:
                VStack(spacing: 10) {
                    Text("a").background(Frame("least text")).frame(minWidth: 100, maxWidth: 200, minHeight: 30, maxHeight: 60, alignment: .bottomTrailing).background(Frame("least"))
                    Text("a").frame(minWidth: 100, idealWidth: 150, maxWidth: 200, minHeight: 20, idealHeight: 30, maxHeight: 40, alignment: .center).fixedSize().background(Frame("ideal"))
                    Text("a").frame(idealWidth: 150, idealHeight: 30).background(Frame("ideal only"))
                    Text("a").frame(maxWidth: .infinity, alignment: .leading).background(Frame("widest"))
                    Text("a").padding(.all).background(Frame("padded"))
                    Text("a").padding(.all, nil).background(Frame("padded by nothing"))
                }
            case 3:
                Grid(alignment: .trailing, horizontalSpacing: 10, verticalSpacing: 10) {
                    GridRow { Text("a").background(Frame("leading a")).gridColumnAlignment(.leading); Text("b").background(Frame("trailing b")) }
                    GridRow { Text("longer text").background(Frame("long 1")); Text("longer text").background(Frame("long 2")) }
                    GridRow { Text("c").background(Frame("leading c")); Text("d").background(Frame("trailing d")) }
                }
            case 4:
                VStack(alignment: .leading, spacing: 10) {
                    Text("plain").background(Frame("guide plain"))
                    Text("moved").background(Frame("guide moved")).alignmentGuide(.leading, computeValue: { $0.width })
                    Text("back").background(Frame("guide back")).alignmentGuide(.leading, computeValue: { _ in -30 })
                }
            default:
                ZStack(alignment: .topTrailing) {
                    Color.gray.frame(width: 200, height: 100)
                    Text("corner").background(Frame("top trailing"))
                }
                .overlay(alignment: .bottom) { Text("low").background(Frame("overlay bottom")) }
                .overlay(alignment: .bottomTrailing) { Text("side").background(Frame("overlay bottom trailing")) }
                .background(alignment: .bottomLeading) { Text("behind").background(Frame("background bottom leading")) }
            }
        }
    }
}
