import SwiftUI
import UniformTypeIdentifiers

private struct Watcher: DropDelegate {
    let name: String
    let refuses: Bool
    var forbids = false
    @Binding var log: String
    func validateDrop(info: DropInfo) -> Bool { print(name, "validate", info.hasItemsConforming(to: [.text])); return !refuses }
    func dropEntered(info: DropInfo) { print(name, "entered") }
    func dropUpdated(info: DropInfo) -> DropProposal? { print("~", name, "updated"); return forbids ? DropProposal(operation: .forbidden) : name == "Moves" ? DropProposal(operation: .move) : nil }
    func dropExited(info: DropInfo) { print(name, "exited") }
    func performDrop(info: DropInfo) -> Bool {
        print(name, "perform", Int(info.location.x.rounded()), Int(info.location.y.rounded()), info.itemProviders(for: [.text]).count)
        info.itemProviders(for: [.text]).first?.loadItem(forTypeIdentifier: "public.text") { item, error in
            print("loaded", item.map { "\(type(of: $0))" } ?? "nil", (item as? Data).map { String(decoding: $0, as: UTF8.self) } ?? "\(item as? String ?? "no text")", error == nil)
        }
        log = name
        return true
    }
}

/// The order of a drop delegate's calls and the place it is told, and `draggable` with `dropDestination`. Needs real touches.
struct DropOrder: View {
    @State private var log = "none"

    var body: some View {
        VStack(spacing: 15) {
            Text("Dropped \(log)")
            Text("Provider").frame(width: 200, height: 60).background(.yellow).onDrag { print("drag starts"); return NSItemProvider(object: "words" as NSString) }
            Text("Typed").frame(width: 200, height: 60).background(.orange).draggable("typed words")
            Text("Moves").frame(width: 200, height: 80).background(.green).onDrop(of: [.text], delegate: Watcher(name: "Moves", refuses: false, log: $log))
            Text("Refuses").frame(width: 200, height: 80).background(.gray).onDrop(of: [.text], delegate: Watcher(name: "Refuses", refuses: true, log: $log))
            Text("Forbids").frame(width: 200, height: 80).background(.red).onDrop(of: [.text], delegate: Watcher(name: "Forbids", refuses: false, forbids: true, log: $log))
            Text("Takes").frame(width: 200, height: 80).background(.blue)
                .dropDestination(for: String.self) { items, place in
                    print("Takes", items, Int(place.x.rounded()), Int(place.y.rounded())); log = "Takes"; return true
                } isTargeted: { print("Takes targeted", $0) }
        }
    }
}
