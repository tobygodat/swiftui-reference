import SwiftUI
import UIKit

final class Model: ObservableObject { @Published var count = 0; var quiet = 0 }

struct Reads: UIViewRepresentable {
    let name: String
    @Binding var value: Int
    @ObservedObject var model: Model
    @State private var taps = 0
    @Environment(\.colorScheme) private var scheme

    final class Coordinator {
        let parent: Reads
        init(_ parent: Reads) { self.parent = parent }
    }
    init(name: String, value: Binding<Int>, model: Model) { print("init \(name)"); self.name = name; _value = value; self.model = model }
    func makeCoordinator() -> Coordinator { print("coordinator \(name)"); return Coordinator(self) }
    func makeUIView(context: Context) -> UILabel {
        print("make \(name) \(value) \(model.count) \(taps) in \(context.coordinator.parent.name)")
        DispatchQueue.main.async { taps = 7 }
        return UILabel()
    }
    func updateUIView(_ label: UILabel, context: Context) {
        print("update \(name) \(value) \(model.count) \(taps) animated \(context.transaction.animation != nil) coordinator has \(context.coordinator.parent.value)")
        label.text = "\(name) \(value) \(model.count) \(taps)"
    }
    static func dismantleUIView(_ label: UILabel, coordinator: Coordinator) { print("dismantle \(coordinator.parent.name)") }
}

struct Quiet: UIViewRepresentable {
    func makeUIView(context: Context) -> UILabel { print("make quiet"); return UILabel() }
    func updateUIView(_ label: UILabel, context: Context) { print("update quiet"); label.text = "quiet" }
}

struct UIViewUpdates: View {
    @StateObject private var model = Model()
    @State private var value = 0
    @State private var other = 0
    @State private var id = 0
    @State private var sheet = false
    var body: some View {
        VStack {
            Reads(name: "A", value: $value, model: model).fixedSize().id(id)
                .onAppear { print("appear A") }.onDisappear { print("disappear A") }
            Quiet().fixedSize().onAppear { print("appear quiet") }
            Text("Other \(other)")
            Button("Value") { value += 1 }
            Button("Animated") { withAnimation { value += 1 } }
            Button("Model") { model.count += 1 }
            Button("Other") { other += 1 }
            Button("Same") { value = value }
            Button("New id") { id += 1 }
            Button("Sheet") { sheet = true }
        }
        .sheet(isPresented: $sheet) {
            VStack {
                Reads(name: "B", value: $value, model: model).fixedSize()
                Button("In sheet") { value += 1 }
                Button("Close") { sheet = false }
            }
        }
    }
}
