import SwiftUI

struct ToolbarPlain: View {
    @State private var step = 0

    var body: some View {
        NavigationStack {
            VStack {
                Text("Step \(step)")
                Button("Next") { step += 1 }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { items }
        }
    }

    @ToolbarContentBuilder private var items: some ToolbarContent {
        if step == 0 {
            ToolbarItem(placement: .topBarLeading) {
                Text("Plain").font(.system(size: 32, weight: .bold)).frame(width: 120, alignment: .leading).padding(.leading, 10)
            }
            .sharedBackgroundVisibility(.hidden)
        } else if step == 1 {
            ToolbarItem(placement: .topBarLeading) { Text("Plain") }.sharedBackgroundVisibility(.hidden)
            ToolbarItem(placement: .topBarTrailing) { Button("Star", systemImage: "star") {} }.sharedBackgroundVisibility(.hidden)
        } else if step == 2 {
            ToolbarItem(placement: .topBarTrailing) { Button("One") {} }
            ToolbarItem(placement: .topBarTrailing) { Button("Two") {} }.sharedBackgroundVisibility(.hidden)
            ToolbarItem(placement: .topBarTrailing) { Button("Six") {} }
        } else {
            ToolbarItem(placement: .topBarLeading) { Text("Plain") }.sharedBackgroundVisibility(.visible)
            ToolbarItem(placement: .topBarTrailing) { Button("Star", systemImage: "star") {} }
        }
    }
}
