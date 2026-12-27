import SwiftUI

struct Badge: View {
    let count: Int
    var body: some View { Text("Badge \(count)") }
    func label() -> String { "Label \(count)" }
}

struct Loud: ViewModifier {
    let mark: String
    func body(content: Content) -> some View { HStack { content; Text(mark) } }
    func note() -> String { "Loud \(mark)" }
}

final class Tally: ObservableObject {
    @Published var total = 0
}

struct Counter: View {
    @StateObject private var tally = Tally()
    var body: some View { Text("Total \(tally.total)") }
    func start() -> Int { tally.total }
}

/// Belongs to no actor, like most helpers in Swift 5 apps.
struct Maker {
    func badge(_ count: Int) -> Badge { Badge(count: count) }
    func title(_ count: Int) -> String { badge(count).label() }
    func loud() -> String { Loud(mark: "!").note() }
    func close(_ dismiss: DismissAction) { dismiss() }
    func open(_ action: OpenURLAction, _ url: URL) { action(url) }
}

/// Work handed to other queues, which Apple accepts from views.
struct Later: View {
    @State private var done = false
    @Binding var count: Int
    func finish() { done = true }
    func start() {
        DispatchQueue.main.async { self.finish() }
        DispatchQueue.main.async { self.count += 10 }
    }
    var body: some View { VStack { Text("Done \(done)"); Button("Later") { start() } } }
}

/// Helpers that build views and bindings without an actor.
struct Parts {
    @ViewBuilder func pair(_ flag: Bool) -> some View {
        if flag { Text("Yes") } else { Text("No") }
        Image(systemName: "star")
    }
    func fixed() -> Binding<Bool> { .constant(true) }
    func reset(_ value: Binding<Int>) { value.wrappedValue = 0 }
}

struct Root: View {
    @State private var count = 1
    private let maker = Maker()
    var body: some View {
        VStack {
            maker.badge(count)
            Text(maker.title(count))
            Text(maker.loud()).modifier(Loud(mark: "?"))
            Counter()
            Later(count: $count)
            Parts().pair(count > 1)
            Text("Fixed \(String(Parts().fixed().wrappedValue))")
            Button("Reset") { Parts().reset($count) }
            Button("Add") { count += 1 }
        }
    }
}
