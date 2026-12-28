import SwiftUI

struct SwipeFingers: View {
    @State private var names = ["Ada", "Bo", "Cy", "Di"]
    @State private var log = "none"

    var body: some View {
        List {
            Text("Log \(log)")
            Section("Delete") {
                ForEach(names, id: \.self) { Text($0) }
                    .onDelete(perform: remove)
                    .onMove(perform: move)
            }
            Section("Actions") {
                Text("full").swipeActions { Button("Trash", role: .destructive) { log = "trash" }; Button("Flag") { log = "flag" }.tint(.orange) }
                Text("partial").swipeActions(allowsFullSwipe: false) { Button("Hide") { log = "hide" } }
                Text("leading").swipeActions(edge: .leading) { Button("Pin", systemImage: "pin") { log = "pin" }.tint(.blue) }
                Button("tappable") { log = "tapped" }.swipeActions { Button("Info") { log = "info" } }
            }
        }
    }

    private func remove(at offsets: IndexSet) { log = "delete \(Array(offsets))"; names.remove(atOffsets: offsets) }
    private func move(from: IndexSet, to: Int) { log = "move \(Array(from)) to \(to)"; names.move(fromOffsets: from, toOffset: to) }
}
