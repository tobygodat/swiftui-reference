import SwiftUI
import UniformTypeIdentifiers

@MainActor private var last = ""
/// Prints a call once, however often it comes in a row.
@MainActor private func note(_ line: String) { if line != last { print(line) }; last = line }

private struct Watcher: DropDelegate {
    let name: String
    @Binding var log: String
    func validateDrop(info: DropInfo) -> Bool { note("\(name) validate \(info.hasItemsConforming(to: [.text]))"); return name != "Refuses" }
    func dropEntered(info: DropInfo) { note("\(name) entered") }
    func dropUpdated(info: DropInfo) -> DropProposal? { note("\(name) updated"); return DropProposal(operation: name == "Forbids" ? .forbidden : .move) }
    func dropExited(info: DropInfo) { note("\(name) exited") }
    func performDrop(info: DropInfo) -> Bool {
        note("\(name) perform \(Int(info.location.x.rounded())) \(Int(info.location.y.rounded())) \(info.itemProviders(for: [.text]).count)")
        info.itemProviders(for: [.text]).first?.loadItem(forTypeIdentifier: "public.text") { item, error in
            print("loaded", item is Data ? "data" : item is String ? "string" : "other", (item as? Data).map { String(decoding: $0, as: UTF8.self) } ?? "no text", error == nil)
        }
        log = name
        return true
    }
}

/// The order of a drop delegate's calls and the place it is told, and `draggable` with `dropDestination`, one target at a time. Needs real touches.
struct DropOrder: View {
    @State private var log = "none"
    @State private var rests = 0
    @State private var target = "Moves"

    var body: some View {
        VStack(spacing: 15) {
            Text("Dropped \(log)")
            HStack(spacing: 15) { ForEach(["Moves", "Refuses", "Forbids", "Takes"], id: \.self) { name in Button("Show \(name)") { target = name } } }.font(.caption)
            Button("Rest") { Task { try? await Task.sleep(for: .seconds(2)); rests += 1 } }
            Text("Rested \(rests)")
            HStack(spacing: 20) {
                Text("Provider").frame(width: 140, height: 60).background(.yellow).onDrag { print("drag starts"); return NSItemProvider(object: "words" as NSString) }
                Text("Typed").frame(width: 140, height: 60).background(.orange).draggable("typed words")
            }
            Color.clear.frame(height: 40)
            if target == "Takes" {
                Text("Takes").frame(width: 300, height: 100).background(.blue)
                    .dropDestination(for: String.self) { items, place in
                        note("Takes \(items) \(Int(place.x.rounded())) \(Int(place.y.rounded()))"); log = "Takes"; return true
                    } isTargeted: { note("Takes targeted \($0)") }
            } else {
                Text(target).frame(width: 300, height: 100).background(.green).onDrop(of: [.text], delegate: Watcher(name: target, log: $log)).id(target)
            }
            Color.clear.frame(height: 150)
        }
    }
}
