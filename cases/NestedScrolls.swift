import SwiftUI

/// Where the outer and the inner scroll view are.
final class Two: @unchecked Sendable {
    var outer = 0.0, inner = 0.0
    func say() { print("outer \(Int(outer.rounded())), inner \(Int(inner.rounded()))") }
}

/// Which of two scroll views, one inside the other, follows a finger.
struct NestedScrolls: View {
    @State private var across = false
    @State private var turn = 0
    @State private var two = Two()

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button("Across") { across = true }
                Button("Say") { two.say() }
                Button("Again") { turn += 1; two = Two() }
            }.frame(height: 40)
            ScrollView {
                VStack(spacing: 0) {
                    Color.yellow.frame(height: 125)
                    inner.frame(height: 200)
                    Color.green.frame(height: 1000)
                }
            }
            .onScrollGeometryChange(for: Double.self) { $0.contentOffset.y } action: { [two] in two.outer = $1 }
            .onScrollPhaseChange { print("outer \($0) to \($1)") }
            .id(turn)
            .accessibilityHidden(true)
            .frame(height: 450)
            .overlay { Color.clear.accessibilityElement().accessibilityLabel("Area").allowsHitTesting(false) }
        }
    }

    private var inner: some View {
        ScrollView(across ? .horizontal : .vertical) {
            Color.blue.frame(width: across ? 1200 : 402, height: across ? 200 : 300)
        }
        .onScrollGeometryChange(for: Double.self) { [across] in across ? $0.contentOffset.x : $0.contentOffset.y } action: { [two] in two.inner = $1 }
        .onScrollPhaseChange { print("inner \($0) to \($1)") }
    }
}
