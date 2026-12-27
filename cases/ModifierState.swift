import SwiftUI
struct Counting: ViewModifier {
    let name: String
    @State private var count = 0
    @Environment(\.isEnabled) private var enabled
    func body(content: Content) -> some View {
        let _ = print("modifier \(name)")
        VStack {
            content
            Text("\(name) \(count) \(enabled)")
            Button("Count \(name)") { count += 1 }
        }
        .onAppear { print("appear \(name)") }
    }
}

struct Inside: View {
    @State private var made = Int.random(in: 1...1)
    var body: some View {
        let _ = print("content")
        Text("content \(made)")
    }
}

struct ModifierState: View {
    @State private var passes = 0
    @State private var wrapped = false
    var body: some View {
        VStack {
            Text("Passes \(passes)")
            Inside().modifier(Counting(name: "plain"))
            Text("two").modifier(Counting(name: "padded")).padding().disabled(passes == 1)
            VStack { if wrapped { Text("x").modifier(Counting(name: "one")) } else { Text("x") } }
            Button("Pass") { passes += 1 }
            Button("Wrap") { wrapped.toggle() }
        }
    }
}
