import SwiftUI

struct Logged: ScrollTargetBehavior {
    func updateTarget(_ target: inout ScrollTarget, context: TargetContext) {
        let from = context.originalTarget.rect.minY
        print("target from \(Int(from.rounded())), axes vertical \(context.axes.contains(.vertical)), container \(Int(context.containerSize.height)), content \(Int(context.contentSize.height))")
        target.rect.origin.y = 120
    }
}

/// Where a finger's drag comes to rest under each snapping rule.
struct ScrollSnaps: View {
    @State private var page = 0
    @State private var row: Int?

    var body: some View {
        VStack(spacing: 0) {
            Button("Next") { page += 1; row = nil }
            Text(verbatim: "row \(row ?? -1)")
            Color.gray.frame(height: 20).accessibilityElement().accessibilityLabel("marker")
            Group {
                switch page {
                case 0: ScrollView { rows }.scrollTargetBehavior(.paging)
                case 1: ScrollView { rows.scrollTargetLayout() }.scrollTargetBehavior(.viewAligned).scrollPosition(id: $row)
                case 2: ScrollView { rows.scrollTargetLayout() }.scrollTargetBehavior(.viewAligned(limitBehavior: .always)).scrollPosition(id: $row)
                case 3: ScrollView { rows }.scrollTargetBehavior(Logged())
                default: ScrollView { rows }.scrollDisabled(true)
                }
            }
            .onScrollPhaseChange { old, new in print("phase \(old) to \(new)") }
            .frame(height: 300)
            Spacer()
        }
    }

    var rows: some View {
        VStack(spacing: 0) { ForEach(0..<20, id: \.self) { Text("s \($0)").frame(height: 80).frame(maxWidth: .infinity).background(Color.gray) } }
    }
}
