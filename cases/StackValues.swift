import SwiftUI

struct Leaf: View {
    let name: String
    var body: some View { Text("text of \(name)").navigationTitle(name).onAppear { print("appear \(name)") }.onDisappear { print("disappear \(name)") } }
}

/// Which ways to fill a stack inside another stack's destination keep iOS from opening it.
struct StackValues: View {
    @State private var kind = ""
    @State private var outer: [Int] = []
    @State private var inner: [Int] = []
    @State private var words: [String] = []
    @State private var path = NavigationPath()

    var body: some View {
        Group {
            switch kind {
            case "both paths": numbers { NavigationStack(path: $inner) { root } }
            case "no inner path": numbers { NavigationStack { root } }
            case "other type":
                numbers { NavigationStack(path: $words) { root.navigationDestination(for: String.self) { Leaf(name: $0) } } }
            case "erased path": numbers { NavigationStack(path: $path) { root } }
            case "no outer path":
                NavigationStack { opener.navigationDestination(for: Int.self) { _ in NavigationStack(path: $inner) { root } } }
            case "no paths":
                NavigationStack { opener.navigationDestination(for: Int.self) { _ in NavigationStack { root } } }
            case "link to path":
                NavigationStack { List { NavigationLink("Open 7") { NavigationStack(path: $inner) { root } } }.navigationTitle("Outer") }
            default:
                VStack {
                    ForEach(["both paths", "no inner path", "other type", "erased path", "no outer path", "no paths", "link to path"], id: \.self) { name in
                        Button(name) { kind = name }
                    }
                }
            }
        }
        .onChange(of: outer) { print("outer path \(outer)") }
        .onChange(of: inner) { print("inner path \(inner)") }
    }

    private func numbers(@ViewBuilder _ stack: @escaping () -> some View) -> some View {
        NavigationStack(path: $outer) { opener.navigationDestination(for: Int.self) { _ in stack() } }
    }

    private var opener: some View { List { NavigationLink("Open 7", value: 7) }.navigationTitle("Outer") }

    private var root: some View {
        List { NavigationLink("Go on") { Leaf(name: "Leaf") } }.navigationTitle("Inner")
            .onAppear { print("appear inner root") }.onDisappear { print("disappear inner root") }
    }
}
