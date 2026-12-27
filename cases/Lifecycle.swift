import SwiftUI

struct Leaf: View {
    let name: String, value: Int

    var body: some View {
        let _ = print("body \(name)")
        Text("\(name) \(value)")
            .onAppear { print("appear \(name)") }
            .onDisappear { print("disappear \(name)") }
            .onChange(of: value, initial: true) { old, new in print("change \(name) \(old) to \(new)") }
            .task(id: value) {
                print("task \(name) \(value) starts")
                do { try await Task.sleep(for: .seconds(600)) } catch { print("task \(name) \(value) cancelled") }
            }
    }
}

struct Lifecycle: View {
    @State private var value = 0
    @State private var shown = true

    var body: some View {
        let _ = print("body parent")
        VStack {
            Button("Add") { print("action"); value += 1; print("action ends, value \(value)") }
            Button("Show or hide") { shown.toggle() }
            if shown {
                Leaf(name: "first", value: value)
                Leaf(name: "second", value: 0)
            }
        }
        .onAppear { print("appear parent") }
        .onChange(of: value) { old, new in print("change parent \(old) to \(new)") }
    }
}
