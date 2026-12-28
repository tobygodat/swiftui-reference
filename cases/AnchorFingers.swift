import SwiftUI

/// Where a scroll view last was. A finger never leaves it at exactly the same point twice, so only places that can repeat are printed.
final class Place: @unchecked Sendable {
    var offset = 0.0, length = 0.0, height = 0.0, said = 0.0
    func note(_ geometry: ScrollGeometry) -> Double {
        (offset, length, height) = (geometry.contentOffset.y, geometry.contentSize.height, geometry.containerSize.height)
        return offset + length * 10000
    }
    func say(_ word: String) {
        let far = length - height
        let spots = [("start", 0), ("end", far), ("center", far / 2)]
        let spot = spots.first { abs($0.1 - offset) < 1 }?.0
        let moved = (offset - said).rounded()
        print("\(word): content \(Int(length)), \(spot.map { "at the \($0)" } ?? "elsewhere, \(word == "grown" ? "moved by \(Int(moved))" : "on the way")")")
        said = offset
    }
}

struct Scroller: View {
    let kind: String
    @State private var count = 40
    @State private var place = Place()

    var body: some View {
        ScrollViewReader { reader in
            HStack {
                Button("More") { count += 5 }
                Button("Row") { reader.scrollTo("r5") }
                Button("Say moved") { place.say("moved") }
                Button("Say grown") { place.say("grown") }
            }.frame(height: 40)
            Group {
                switch kind {
                case "center": rows.defaultScrollAnchor(.center, for: .initialOffset)
                case "sizes": rows.defaultScrollAnchor(.bottom, for: .sizeChanges)
                default: rows.defaultScrollAnchor(.bottom)
                }
            }
            .frame(height: 400)
            .overlay { Color.clear.accessibilityElement().accessibilityLabel("Area").allowsHitTesting(false) }
        }
    }

    private var rows: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(0..<count, id: \.self) { row in Text("r\(row)").frame(maxWidth: .infinity).frame(height: 40).id("r\(row)") }
            }.accessibilityHidden(true)
        }
        .onScrollGeometryChange(for: Double.self) { [place] in place.note($0) } action: { _, _ in }
    }
}

/// Whether a scroll view goes back to its anchor when its content grows after a finger or `scrollTo` has moved it.
struct AnchorFingers: View {
    @State private var kind = ""
    var body: some View {
        VStack(spacing: 0) {
            if kind.isEmpty {
                ForEach(["bottom", "center", "sizes"], id: \.self) { name in Button("Show \(name)") { kind = name } }
            } else {
                Scroller(kind: kind)
            }
        }
    }
}
