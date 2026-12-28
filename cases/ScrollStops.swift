import SwiftUI

/// Where a finger's drag comes to rest beside each other: horizontal shelves, margins, spacing, limits and the end of the content.
struct ScrollStops: View {
    @State private var page = 0
    @State private var row: Int?

    var body: some View {
        VStack(spacing: 0) {
            Button("Next") { page += 1; row = nil }
            Text(verbatim: "row \(row ?? -1)")
            Group {
                switch page {
                case 0: shelf(200).scrollTargetBehavior(.viewAligned).scrollPosition(id: $row)
                case 1: shelf(200).contentMargins(.horizontal, 20, for: .scrollContent).scrollTargetBehavior(.viewAligned).scrollPosition(id: $row)
                case 2: shelf(100).scrollTargetBehavior(.viewAligned(limitBehavior: .never)).scrollPosition(id: $row)
                case 3: shelf(100).scrollTargetBehavior(.viewAligned(limitBehavior: .always)).scrollPosition(id: $row)
                case 4: shelf(100).scrollTargetBehavior(.paging).scrollPosition(id: $row)
                case 5: shelf(200).scrollPosition(id: $row)
                default: shelf(200).scrollPosition(id: $row, anchor: .center)
                }
            }
            .frame(height: 200)
            .overlay { Color.clear.accessibilityElement().accessibilityLabel("Shelf").allowsHitTesting(false) }
            Spacer()
        }
        .onChange(of: row) { print("row \($0 ?? -1) to \($1 ?? -1)") }
    }

    func shelf(_ width: CGFloat) -> some View {
        ScrollView(.horizontal) {
            HStack(spacing: 10) {
                ForEach(0..<12, id: \.self) { Text("s \($0)").frame(width: width, height: 200).background(Color.gray) }
            }
            .scrollTargetLayout()
        }
    }
}
