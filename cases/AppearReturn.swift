import SwiftUI

struct Mark: View {
    let name: String
    init(_ name: String) { self.name = name }
    var body: some View { Text(name).onAppear { print("appear \(name)") }.onDisappear { print("disappear \(name)") } }
}

struct AppearReturn: View {
    @State private var shown = false
    @State private var numbers = [1, 2]
    var body: some View {
        NavigationStack {
            VStack {
                Button("Show") { shown.toggle() }
                Button("Append") { numbers.append(numbers.count + 1) }
                NavigationLink("Open") { Text("Detail") }
                Mark("a")
                HStack { Mark("b"); Mark("c") }.onAppear { print("appear row") }.onDisappear { print("disappear row") }
                if shown { Mark("yes") } else { Mark("no") }
                Mark("d")
                ForEach(numbers, id: \.self) { Mark("item \($0)") }
                Mark("e")
            }.onAppear { print("appear root") }.onDisappear { print("disappear root") }
        }
    }
}
