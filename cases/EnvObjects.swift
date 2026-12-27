import SwiftUI
import Observation

@MainActor final class Counter: ObservableObject {
    let name: String
    @Published var count = 0
    @Published var on = false
    init(_ name: String) { self.name = name }
}

@Observable @MainActor final class Store { var count = 0 }

struct Reader: View {
    let place: String
    @EnvironmentObject private var counter: Counter
    var body: some View {
        Text("\(place) \(counter.name) \(counter.count) \(counter.on)")
        Toggle("\(place) on", isOn: $counter.on)
    }
}

struct StoreReader: View {
    let place: String
    @Environment(Store.self) private var store: Store?
    var body: some View { Text("\(place) store \(store.map { "\($0.count)" } ?? "none")") }
}

struct EnvObjects: View {
    @StateObject private var outer = Counter("outer")
    @StateObject private var inner = Counter("inner")
    @State private var swapped = false
    @State private var store = Store()

    var body: some View {
        VStack {
            Reader(place: "A")
            VStack { Reader(place: "B") }.environmentObject(swapped ? outer : inner)
            Reader(place: "C").environmentObject(inner).environmentObject(outer)
            StoreReader(place: "in").environment(store)
            StoreReader(place: "out")
            Button("Add outer") { outer.count += 1 }
            Button("Add inner") { inner.count += 1 }
            Button("Flip") { inner.on.toggle() }
            Button("Swap") { swapped.toggle() }
            Button("Store") { store.count += 1 }
        }
        .environmentObject(outer)
    }
}
