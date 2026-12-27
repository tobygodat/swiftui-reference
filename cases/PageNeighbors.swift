import SwiftUI

struct Leaf: View {
    let name: String
    var body: some View { Text("leaf \(name)").onAppear { print("appear \(name)") }.onDisappear { print("disappear \(name)") } }
}

/// When the pages beside the shown one appear and disappear.
struct PageNeighbors: View {
    @State private var page = 1
    @State private var turn = 0
    var body: some View {
        VStack(spacing: 0) {
            Text("page \(page)")
            HStack { Button("Third") { page = 3 }; Button("Again") { turn += 1 } }
            TabView(selection: $page) {
                ForEach(1..<6) { Leaf(name: "\($0)").tag($0) }
            }.tabViewStyle(.page).id(turn)
        }.onChange(of: page) { print("page \(page)") }
    }
}
