import SwiftUI

/// Where a scroll view is, and how far past its top it has been.
final class Spot: @unchecked Sendable {
    var offset = 0.0, least = 0.0
    func say() { print("offset \(Int(offset.rounded())), least \(Int(least.rounded()))"); least = offset }
}

extension View {
    /// Notes the offset from the top and prints the phases of a scroll.
    func watched(_ spot: Spot) -> some View {
        onScrollGeometryChange(for: Double.self) { $0.contentOffset.y + $0.contentInsets.top } action: { _, now in
            spot.offset = now
            spot.least = min(spot.least, now)
        }
        .onScrollPhaseChange { print("phase \($0) to \($1)") }
    }
}

/// How far a finger moves on a button before the scroll view takes over, and whether the button still counts a tap.
struct FingerScrolls: View {
    @State private var list = false
    @State private var turn = 0
    @State private var spot = Spot()

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button("List") { list = true }
                Button("Say") { spot.say() }
                Button("Again") { turn += 1; spot = Spot() }
            }.frame(height: 40)
            Group {
                if list {
                    List(0..<40, id: \.self) { row in Button("b \(row)") { print("tap on \(row)") } }.watched(spot)
                } else {
                    ScrollView {
                        VStack(spacing: 0) {
                            ForEach(0..<40, id: \.self) { row in
                                Button { print("tap on \(row)") } label: { Text("b \(row)").frame(maxWidth: .infinity).frame(height: 50).contentShape(Rectangle()) }
                            }
                        }
                    }.watched(spot)
                }
            }
            .id(turn)
            .accessibilityHidden(true)
            .frame(height: 450)
            .overlay { Color.clear.accessibilityElement().accessibilityLabel("Area").allowsHitTesting(false) }
        }
    }
}
