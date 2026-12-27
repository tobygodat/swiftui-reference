import Combine
import SwiftUI

final class Model: ObservableObject {
    @Published var text = ""
    @Published var number = 0
    let sent = PassthroughSubject<Int, Never>()
}

struct ReceiveLoops: View {
    @StateObject private var model = Model()
    @State private var draft = "a1b2"
    @State private var hidden = 0
    @State private var shown = 0
    @State private var log = "idle"

    var body: some View {
        let _ = print("body")
        VStack {
            Text("Draft \(draft)")
                .onReceive(Just(draft)) { value in
                    print("draft \(value)")
                    let digits = value.filter(\.isNumber)
                    if digits != value { draft = digits }
                }
            Text("Shown \(shown)")
                .onReceive(Just(1)) { _ in
                    hidden += 1
                    print("hidden \(hidden)")
                }
                .onReceive([1, 2, 3].publisher) { print("sequence \($0)") }
            Text("Model \(model.number), \(log)")
                .onReceive(model.$number) { print("number \($0), property is \(model.number)") }
                .onReceive(model.objectWillChange) { print("will change, number is \(model.number)") }
                .onReceive(model.sent) { value in
                    print("sent \(value) begins")
                    if value < 3 { model.sent.send(value + 1) }
                    print("sent \(value) ends")
                }
            Button("Letters") { draft = "9z8" }
            Button("Redraw") { shown += 1; print("redraw ends") }
            Button("Number") { model.number = 5; print("first set"); model.number = 6; print("number ends") }
            Button("Send") { model.sent.send(1); log = "sent"; print("send ends") }
            Button("Same") { shown = shown; print("same ends") }
        }
    }
}
