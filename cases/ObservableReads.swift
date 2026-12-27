import Observation
import SwiftUI

@Observable final class Model {
    var a = 0
    var b = 0
    var useB = false
}

struct ReadsA: View {
    let model: Model
    var body: some View {
        let _ = print("ReadsA.body")
        Text("A \(model.a)")
    }
}

struct ReadsEither: View {
    let model: Model
    var body: some View {
        let _ = print("ReadsEither.body")
        Text(model.useB ? "Either B \(model.b)" : "Either A \(model.a)")
    }
}

struct ReadsNone: View {
    let model: Model
    var body: some View {
        let _ = print("ReadsNone.body")
        Text("None")
    }
}

struct ObservableReads: View {
    @State private var model = Model()

    var body: some View {
        let _ = print("ObservableReads.body")
        VStack {
            ReadsA(model: model)
            ReadsEither(model: model)
            ReadsNone(model: model)
            Button("Add A") { model.a += 1 }
            Button("Add B") { model.b += 1 }
            Button("Same A") { model.a = model.a }
            Button("Add A twice") { model.a += 1; model.a += 1 }
            Button("Use B") { model.useB = true }
        }
    }
}
