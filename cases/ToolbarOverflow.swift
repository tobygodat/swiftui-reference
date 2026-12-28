import SwiftUI

struct ToolbarOverflow: View {
    @State private var step = 0

    var body: some View {
        NavigationStack {
            VStack {
                Text("Step \(step)")
                Button("Next") { step += 1 }
            }
            .navigationTitle("Bar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { items }
        }
    }

    @ViewBuilder private var actions: some View {
        Button("First", systemImage: "star") {}
        Button("Second") {}
    }

    @ToolbarContentBuilder private var items: some ToolbarContent {
        if step == 0 {
            ToolbarItem(placement: .topBarPinnedTrailing) { Button("Gear", systemImage: "gear") {} }
            ToolbarOverflowMenu { actions }
        } else if step == 1 {
            ToolbarOverflowMenu { actions }
            ToolbarItem(placement: .topBarTrailing) { Button("One") {} }
            ToolbarItem(placement: .primaryAction) { Button("Two") {} }.visibilityPriority(.high)
        } else if step == 2 {
            ToolbarItem(placement: .topBarTrailing) { Button("One") {} }.visibilityPriority(.low)
            ToolbarItem(placement: .topBarTrailing) { Button("Two") {} }.visibilityPriority(.high)
        } else {
            ToolbarOverflowMenu { actions }
        }
    }
}
