import SwiftUI

final class Ledger: ObservableObject {
    @Published var lines = 0
}

/// Swift 6 rejects this memberwise initializer.
struct Desk {
    @StateObject var ledger = Ledger()
}

extension Desk: View {
    var body: some View { Text("Lines \(ledger.lines)") }
}

final class Notebook {
    /// Swift 6 rejects shared mutable state.
    static var shared = Notebook()
    var pages = 1
}

struct Root: View {
    var body: some View {
        VStack {
            Desk()
            Text("Pages \(Notebook.shared.pages)")
        }
    }
}
