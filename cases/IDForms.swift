import SwiftUI
struct Tally: View {
    let name: String
    @State private var count = 0
    var body: some View {
        Text("\(name) \(count)").onAppear { print("appear \(name)") }.onDisappear { print("disappear \(name)") }
        if name == "inner" { Button("Add") { count += 1 } }
    }
}

struct IDForms: View {
    @State private var id = "a"
    @State private var passes = 0
    @State private var first = 0
    var body: some View {
        VStack {
            Text("Passes \(passes)")
            VStack { Tally(name: "inner") }.id(id).padding()
            VStack { Tally(name: "optional") }.id(id == "a" ? nil : id as String?)
            ForEach(first..<first + 2, id: \.self) { row in VStack { Tally(name: "row \(row)") }.id("fixed") }
            Button("Same") { passes += 1 }
            Button("New") { id += "b" }
            Button("Row") { first += 1 }
        }
        .onChange(of: id) { print("id \(id)") }
    }
}
