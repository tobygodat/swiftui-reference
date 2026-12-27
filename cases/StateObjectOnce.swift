import SwiftUI

@MainActor final class Model: ObservableObject {
    static var made = 0
    let serial: Int
    @Published var value = 0

    init(_ name: String) {
        Self.made += 1
        serial = Self.made
        print("make \(name) \(serial)")
    }

    deinit { print("release \(serial)") }
}

struct Holder: View {
    @StateObject private var used = Model("used")
    @StateObject private var unused = Model("unused")

    init() { print("Holder.init") }

    var body: some View {
        let _ = print("Holder.body")
        Text("Model \(used.serial) value \(used.value)")
        Button("Change") { used.value += 1 }
    }
}

struct StateObjectOnce: View {
    @State private var passes = 0
    @State private var id = 0
    @State private var shown = true

    var body: some View {
        let _ = print("StateObjectOnce.body")
        VStack {
            Text("Passes \(passes)")
            Button("Pass") { passes += 1 }
            Button("New ID") { id += 1 }
            Button("Show or hide") { shown.toggle() }
            if shown { VStack { Holder() }.id(id) }
        }
    }
}
