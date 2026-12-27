import SwiftUI

struct ListEdits: View {
    @State private var names = ["Ada", "Bo", "Cy", "Di", "Ed"]
    @State private var other = ["x", "y", "z"]
    @State private var log = "none"

    var body: some View {
        NavigationStack {
            List {
                Text("Log \(log)")
                Section("Edit") {
                    ForEach(names, id: \.self) { name in Text(name).deleteDisabled(name == "Cy").moveDisabled(name == "Di") }
                        .onDelete { print("delete \(Array($0))"); names.remove(atOffsets: $0) }
                        .onMove { print("move \(Array($0)) to \($1)"); names.move(fromOffsets: $0, toOffset: $1) }
                }
                Section("Swipe") {
                    ForEach(other, id: \.self) { name in
                        Text("row \(name)")
                            .swipeActions(edge: .trailing, allowsFullSwipe: name == "x") {
                                Button("Trash", role: .destructive) { log = "trash \(name)" }
                                Button("Flag") { log = "flag \(name)" }.tint(.orange)
                            }
                            .swipeActions(edge: .leading) { Button("Pin") { log = "pin \(name)" } }
                    }.onDelete { log = "deleted \(Array($0))" }
                    Text("plain").swipeActions { Button { log = "icon" } label: { Label("Star", systemImage: "star") } }
                }
                Button("Move by code") { names.move(fromOffsets: [0, 2], toOffset: 4) }
            }
            .toolbar { EditButton() }
        }
    }
}
