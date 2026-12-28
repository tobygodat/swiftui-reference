import SwiftUI

/// Where a scroll view is, and how far past its top it has been.
final class PullSpot: @unchecked Sendable {
    var offset = 0.0, least = 0.0
    func say() { print("offset \(Int(offset.rounded())), least \(Int(least.rounded()))"); least = offset }
}

/// How far a finger pulls before `refreshable` runs, and whether it runs before the finger lifts.
struct PullRefresh: View {
    @State private var list = true
    @State private var turn = 0
    @State private var spot = PullSpot()

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button("Scroll view") { list = false }
                Button("Say") { spot.say() }
                Button("Again") { turn += 1; spot = PullSpot() }
            }.frame(height: 40)
            Group {
                if list {
                    List(0..<40, id: \.self) { Text("row \($0)") }
                } else {
                    ScrollView { VStack(spacing: 0) { ForEach(0..<40, id: \.self) { Text("row \($0)").frame(maxWidth: .infinity).frame(height: 50) } } }
                }
            }
            .refreshable {
                print("refresh starts")
                try? await Task.sleep(for: .seconds(0.2))
            }
            .onScrollGeometryChange(for: Double.self) { $0.contentOffset.y + $0.contentInsets.top } action: { [spot] _, now in
                spot.offset = now
                spot.least = min(spot.least, now)
            }
            .onScrollPhaseChange { print("phase \($0) to \($1)") }
            .id(turn)
            .accessibilityHidden(true)
            .frame(height: 450)
            .overlay { Color.clear.accessibilityElement().accessibilityLabel("Area").allowsHitTesting(false) }
        }
    }
}
