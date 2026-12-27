import SwiftUI

// Which bodies run when @State changes: read in the body, only in an action, only passed on, read once and no longer.

@MainActor enum Log { static var actions = 0 }

struct Passes: View {
    @Binding var text: String
    @Binding var on: Bool
    var body: some View {
        let _ = print("Passes.body")
        TextField("Name", text: $text)
        Toggle("Switch", isOn: $on)
    }
}

struct ReadsBinding: View {
    @Binding var text: String
    var body: some View {
        let _ = print("ReadsBinding.body")
        Text("Read \(text)")
    }
}

struct Own: View {
    @State private var count = 0
    @State private var hidden = 0
    var body: some View {
        let _ = print("Own.body")
        Button("Own \(count)") { count += 1 }
        Button("Hide") { hidden += 1 }
        Button("Own same") { count = count }
    }
}

struct Sometimes: View {
    @State private var reads = true
    @State private var value = 0
    var body: some View {
        let _ = print("Sometimes.body")
        Text(reads ? "Value \(value)" : "No value")
        Button("Change value") { value += 1 }
        Button("Stop reading") { reads = false }
    }
}

struct Custom: View {
    let value: Binding<Int>
    var body: some View {
        let _ = print("Custom.body")
        Text("Custom \(value.wrappedValue)")
    }
}

struct Named: Equatable {
    var id = 1
    var name = "first"
    static func == (a: Named, b: Named) -> Bool { a.id == b.id }
}

struct EqualState: View {
    @State private var named = Named()
    @State private var redraws = 0
    var body: some View {
        let _ = print("EqualState.body")
        Text("Named \(named.name)")
        Button("Rename") { named.name = "second" }
        Button("Redraw equal \(redraws)") { redraws += 1 }
    }
}

struct StateReads: View {
    @State private var text = "start"
    @State private var on = false
    @State private var number = 0
    @State private var redraws = 0
    var body: some View {
        let _ = print("StateReads.body")
        VStack {
            Passes(text: $text, on: $on)
            ReadsBinding(text: $text)
            Own()
            Sometimes()
            EqualState()
            Custom(value: Binding(get: { number }, set: { number = $0 }))
            Button("Set text") { Log.actions += 1; text = "set \(Log.actions)" }
            Button("Set number") { number += 1 }
            Button("Redraw \(redraws), actions \(Log.actions)") { redraws += 1 }
        }
    }
}
