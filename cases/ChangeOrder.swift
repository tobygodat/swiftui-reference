import SwiftUI
struct Child: View {
    let value: Int
    @State private var seen = -1
    var body: some View {
        Text("Child \(value) seen \(seen)")
            .onChange(of: value, initial: true) { print("child initial, value \(value)"); seen = value }
            .onChange(of: value) { old, new in print("child \(old) to \(new)") }
            .onAppear { print("child appear") }
    }
}

struct Old: View {
    let value: Int
    var body: some View {
        Text("Old \(value)").onChange(of: value) { new in print("one argument \(new), captured \(value)") }
    }
}

struct ChangeOrder: View {
    @State private var value = 0
    @State private var shown = false
    @State private var chain = 0
    @State private var last = "none"
    var body: some View {
        VStack {
            Text("Value \(value) chain \(chain) last \(last)")
            Child(value: value)
            Old(value: value)
            if shown { Child(value: value * 10) }
            Button("Add") { value += 1 }
            Button("Twice") { value += 1; value += 1 }
            Button("Same") { value += 1; value -= 1 }
            Button("Show") { shown.toggle() }
            Button("Chain") { chain = 1 }
        }
        .onChange(of: value) { old, new in print("parent \(old) to \(new)"); last = "\(old) \(new)" }
        .onChange(of: chain) { old, new in print("chain \(old) to \(new)"); if new < 4 { chain += 1 } }
        .onChange(of: [value, chain]) { old, new in print("both \(old) to \(new)") }
    }
}
