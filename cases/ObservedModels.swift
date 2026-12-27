import Combine
import SwiftUI

final class Counter: ObservableObject {
    let name: String
    @Published var count = 0
    @Published var text = "start"
    @Published var on = false
    init(_ name: String) { self.name = name; print("make \(name)") }
}

struct Child: View {
    @ObservedObject var model: Counter
    var body: some View {
        VStack {
            Text("\(model.name) \(model.count) \(model.text)")
            Button("Add child") { model.count += 1 }
            Toggle("Switch", isOn: $model.on)
            TextField("Name", text: $model.text)
            Text(model.on ? "is on" : "is off")
        }
    }
}

struct Fresh: View {
    @ObservedObject var model = Counter("fresh")
    var body: some View { Button("Fresh \(model.count)") { model.count += 1 } }
}

struct ObservedModels: View {
    @State private var first = true
    @State private var redraws = 0
    @StateObject private var a = Counter("a")
    @StateObject private var b = Counter("b")
    var body: some View {
        VStack {
            Child(model: first ? a : b)
            Button("Swap") { first.toggle() }
            Button("Redraw \(redraws)") { redraws += 1 }
            Button("Add from parent") { a.count += 10 }
            Fresh()
        }
    }
}
