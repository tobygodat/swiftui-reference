import SwiftUI

enum Trouble: LocalizedError {
    case full
    var errorDescription: String? { "Disk is full" }
    var recoverySuggestion: String? { "Delete something" }
}
struct Note: Identifiable { let id: String }

/// The older `Alert` and its buttons, and the alert for an error.
struct OldAlerts: View {
    @State private var two = false
    @State private var one = false
    @State private var bare = false
    @State private var note: Note?
    @State private var failed = false
    @State private var trouble: Trouble?
    @State private var last = "none"
    var body: some View {
        VStack(spacing: 12) {
            Button("Two") { two = true }.alert(isPresented: $two) {
                Alert(title: Text("Two title"), message: Text("Two message"), primaryButton: .destructive(Text("Remove"), action: { last = "removed" }), secondaryButton: .cancel(Text("Keep"), action: { last = "kept" }))
            }
            Button("One") { one = true }.alert(isPresented: $one) { Alert(title: Text("One title"), dismissButton: .cancel()) }
            Button("Bare") { bare = true }.alert(isPresented: $bare) { Alert(title: Text("Bare title"), message: Text("Bare message")) }
            Button("Item") { note = Note(id: "seven") }.alert(item: $note) { note in
                Alert(title: Text("Item \(note.id)"), primaryButton: .default(Text("Fine"), action: { last = "fine" }), secondaryButton: .destructive(Text("Drop"), action: { last = "dropped" }))
            }
            Button("Fail") { trouble = .full; failed = true }.alert(isPresented: $failed, error: trouble) { Button("Retry") { last = "retried" } }
            Text("last \(last) \(two) \(one) \(bare) \(note == nil) \(failed)")
        }
    }
}
