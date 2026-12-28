import SwiftUI

/// What a `ScrollPosition` reports after moves by code, with animation, and by a finger.
struct ScrollMoves: View {
    @State private var position = ScrollPosition(edge: .top)

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button("Glide") { withAnimation(.linear(duration: 0.3)) { position.scrollTo(y: 300) } }
                Button("Row 20") { withAnimation { position.scrollTo(id: 20, anchor: .center) } }
                Button("End") { position.scrollTo(edge: .bottom) }
                Button("New") { position = ScrollPosition(y: 60) }
            }
            Text(verbatim: "id \(position.viewID(type: Int.self).map(String.init) ?? "nil") edge \(position.edge.map { "\($0)" } ?? "nil")")
            Text(verbatim: "y \(position.y.map { "\($0)" } ?? "nil") point \(position.point.map { "\($0)" } ?? "nil") user \(position.isPositionedByUser)")
            ScrollView {
                LazyVStack(spacing: 0) { ForEach(0..<40, id: \.self) { Text("row \($0)").frame(height: 40).frame(maxWidth: .infinity) } }.scrollTargetLayout()
            }
            .scrollPosition($position)
            .frame(height: 400)
            .onScrollPhaseChange { print("phase \($0) to \($1)") }
            .onChange(of: position.isPositionedByUser) { print("by user \($1)") }
            .overlay { Text("Middle").allowsHitTesting(false) }
        }
    }
}
