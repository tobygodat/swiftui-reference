import SwiftData
import SwiftUI

@Model final class Memo {
    var text: String
    init(_ text: String) { self.text = text }
}

/// When the main context saves by itself after a change. The times are rounded, because they vary.
struct SwiftDataAutosave: View {
    var body: some View { Memos().modelContainer(for: Memo.self, inMemory: true) }
}

struct Memos: View {
    @Query private var memos: [Memo]
    @Environment(\.modelContext) private var context
    @State private var phase = "start"

    var body: some View {
        VStack {
            Text("Phase \(phase)")
            Text("Memos \(memos.count)")
            Button("Insert") { watch("insert") { context.insert(Memo("a")) } }
            Button("Edit") { watch("edit") { memos.first?.text += "b" } }
        }
        .onReceive(NotificationCenter.default.publisher(for: ModelContext.didSave)) { _ in print("saved") }
    }

    private func watch(_ name: String, _ change: () -> Void) {
        change()
        print("\(name): changes at once \(context.hasChanges)")
        phase = "\(name) running"
        Task {
            var waited = 0
            for step in [0, 100, 400, 500, 1000, 3000, 5000, 10000, 20000] {
                try? await Task.sleep(for: .milliseconds(step))
                waited += step
                if !context.hasChanges { break }
            }
            print("\(name): \(context.hasChanges ? "still unsaved after" : "saved within") \(waited) ms")
            print("\(name): another context sees \((try? ModelContext(context.container).fetchCount(FetchDescriptor<Memo>())) ?? -1)")
            phase = "\(name) done"
        }
    }
}
