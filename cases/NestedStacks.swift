import SwiftUI

struct InnerStack: View {
    var body: some View {
        NavigationStack {
            List { NavigationLink("Go on") { Leaf(name: "Leaf") } }
                .navigationTitle("Inner")
                .toolbar { Button("Inner item") { print("inner item") } }
                .onAppear { print("appear inner root") }.onDisappear { print("disappear inner root") }
        }
        .onAppear { print("appear inner stack") }.onDisappear { print("disappear inner stack") }
    }
}

struct InnerOld: View {
    var body: some View {
        NavigationView {
            List { NavigationLink("Go on", destination: Leaf(name: "Leaf")) }.navigationBarTitle("Inner")
                .onAppear { print("appear inner root") }.onDisappear { print("disappear inner root") }
        }
    }
}

struct Leaf: View {
    let name: String
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        VStack { Text("text of \(name)"); Button("Dismiss") { dismiss() } }.navigationTitle(name)
            .onAppear { print("appear \(name)") }.onDisappear { print("disappear \(name)") }
    }
}

/// What iOS shows when one navigation container is inside another: whose bar, title and items, and which one goes back.
struct NestedStacks: View {
    @State private var kind = ""
    @State private var outer: [Int] = []
    @State private var inner: [Int] = []

    var body: some View {
        Group {
            switch kind {
            case "direct": NavigationStack { InnerStack().toolbar { Button("Outer item") { print("outer item") } } }
            case "titled": NavigationStack { InnerStack().navigationTitle("Outer") }
            case "beside": NavigationStack { VStack { Text("above"); InnerStack() }.navigationTitle("Outer") }
            case "pushed":
                NavigationStack {
                    List { NavigationLink("Open stack") { InnerStack() } }.navigationTitle("Outer")
                }
            case "value":
                NavigationStack(path: $outer) {
                    List { NavigationLink("Open 7", value: 7) }.navigationTitle("Outer")
                        .navigationDestination(for: Int.self) { number in
                            NavigationStack(path: $inner) {
                                List { NavigationLink("Inner 1", value: 1) }.navigationTitle("Inner of \(number)")
                                    .navigationDestination(for: Int.self) { Leaf(name: "Inner leaf \($0)") }
                            }
                        }
                }
            case "old": NavigationView { InnerOld().navigationBarTitle("Outer") }
            case "old pushed":
                NavigationView {
                    List { NavigationLink("Open view", destination: InnerOld()) }.navigationBarTitle("Outer", displayMode: .inline)
                }
            case "mixed": NavigationStack { List { NavigationLink("Open view") { InnerOld() } }.navigationTitle("Outer") }
            case "tabs":
                NavigationStack {
                    TabView {
                        InnerStack().tabItem { Label("One", systemImage: "star") }
                        Text("two").tabItem { Label("Two", systemImage: "heart") }
                    }.navigationTitle("Outer")
                }
            default:
                VStack {
                    ForEach(["direct", "titled", "beside", "pushed", "value", "old", "old pushed", "mixed", "tabs"], id: \.self) { name in
                        Button(name) { kind = name }
                    }
                }
            }
        }
        .onChange(of: outer) { print("outer path \(outer)") }
        .onChange(of: inner) { print("inner path \(inner)") }
    }
}
