import SwiftUI

/// Where the scroll view is.
final class RowSpot: @unchecked Sendable { var offset = 0.0 }

struct GestureRow: View {
    let kind: String
    @State private var changed = false

    private var drag: some Gesture {
        DragGesture()
            .onChanged { _ in if !changed { print("drag changes") }; changed = true }
            .onEnded { print("drag ends at \(Int($0.translation.width.rounded())) \(Int($0.translation.height.rounded()))"); changed = false }
    }

    var body: some View {
        let row = Color.orange.frame(height: 50).contentShape(Rectangle())
        switch kind {
        case "drag": row.gesture(drag)
        case "both": row.simultaneousGesture(drag)
        case "long": row.onLongPressGesture { print("long press") }
        case "watched": row.onLongPressGesture { print("long press") } onPressingChanged: { print("pressing \($0)") }
        case "tapped": row.onTapGesture { print("tap") }
        default: row
        }
    }
}

/// Whether a scroll view still follows a finger that starts on a row with a gesture of its own, and what the gesture is told.
struct ScrollRowGestures: View {
    @State private var kind = "none"
    @State private var spot = RowSpot()

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                ForEach(["drag", "both", "long", "watched", "tapped"], id: \.self) { name in Button(name) { kind = name; spot = RowSpot() } }
                Button("Say") { print("offset \(Int(spot.offset.rounded()))") }
            }.frame(height: 40)
            ScrollView {
                VStack(spacing: 0) { ForEach(0..<40, id: \.self) { _ in GestureRow(kind: kind) } }
            }
            .onScrollGeometryChange(for: Double.self) { $0.contentOffset.y } action: { [spot] in spot.offset = $1 }
            .onScrollPhaseChange { print("phase \($0) to \($1)") }
            .id(kind)
            .accessibilityHidden(true)
            .frame(height: 450)
            .overlay { Color.clear.accessibilityElement().accessibilityLabel("Area").allowsHitTesting(false) }
        }
    }
}
