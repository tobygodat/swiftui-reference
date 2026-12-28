import SwiftUI

extension View {
    func says(_ name: String) -> some View { onAppear { print("appear \(name)") }.onDisappear { print("disappear \(name)") } }
}

struct Screen: View {
    let number: Int
    @Binding var path: [Int]
    var body: some View {
        VStack { Text("Screen \(number)"); Button("Go \(number + 1)") { path.append(number + 1) } }
            .navigationTitle("Title \(number)").says("screen \(number)")
    }
}

/// The order in which the views of a tab say that they appear and disappear, when another tab is selected and when the tab comes back.
struct HiddenTabOrder: View {
    @State private var kind = ""
    @State private var path: [Int] = []
    var body: some View {
        if kind.isEmpty {
            Button("Texts") { kind = "texts" }
            Button("Stack") { kind = "stack" }
        } else {
            TabView {
                Tab("One", systemImage: "star") {
                    if kind == "texts" {
                        VStack { Text("a").says("text a"); Text("b").says("text b") }.says("column")
                    } else {
                        NavigationStack(path: $path) {
                            VStack { Text("Root"); Button("Go 1") { path = [1] } }.navigationTitle("Title")
                                .navigationDestination(for: Int.self) { Screen(number: $0, path: $path) }
                                .says("root")
                        }.says("stack")
                    }
                }
                Tab("Two", systemImage: "circle") { Text("Second").says("second") }
            }
        }
    }
}
