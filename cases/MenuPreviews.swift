import SwiftUI

/// A context menu's preview: its own view, a shape for it, and the picture of the row it belongs to. Needs real touches.
struct MenuPreviews: View {
    var body: some View {
        VStack(spacing: 30) {
            Text("Shaped").padding(20).background(.yellow).contentShape(.contextMenuPreview, .rect(cornerRadius: 20)).contextMenu { Button("One") {} }
            Text("Square").padding(20).background(.orange).contextMenu { Button("Two") {} }
            Text("Own").padding(20).background(.green).contextMenu { Button("Three") {} } preview: {
                Color.purple.frame(width: 300, height: 200).overlay { Text("Large preview") }
            }
            Text("Tall").padding(20).background(.cyan).contextMenu { Button("Four") {} } preview: {
                Color.purple.frame(width: 600, height: 1200).overlay { Text("Huge preview") }
            }
        }
    }
}
