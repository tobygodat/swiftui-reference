import SwiftUI

import Observation

@MainActor final class Ledger: ObservableObject {
    static var created = 0
    static weak var recent: Ledger?
    let serial: Int
    @Published private var entries: [String] = []
    private var notifications = 0

    init() {
        Self.created += 1
        serial = Self.created
    }

    func post() {
        Self.recent = self
        withObservationTracking {
            _ = entries
        } onChange: {
            MainActor.assumeIsolated { self.notifications += 1 }
        }
        entries.append("stamp")
    }

    var summary: String { "#\(serial) \(entries.count) posts, \(notifications) notices" }
}

struct Desk: View {
    let name: String
    @StateObject private var book = Ledger()
    @State private var open = false

    var body: some View {
        Text("\(name) \(book.summary)")
        Button("Post \(name)", action: book.post)
        Toggle("Open \(name)", isOn: $open)
    }
}

struct Root: View {
    @StateObject private var office = Ledger()
    @StateObject private var unused = Ledger()
    @State private var desks = ["East", "West"]
    @State private var released = false

    var body: some View {
        Text("Office \(office.summary)")
        Text("Created \(Ledger.created)")
        Button("Reverse") { desks.reverse() }
        Button("Remove") { desks.removeAll { $0 == "East" } }
        Button("Check release") { released = Ledger.recent == nil }
        if released { Text("Released") }
        Button("Restore") { desks.append("East") }
        ForEach(desks, id: \.self) { Desk(name: $0) }
    }
}
