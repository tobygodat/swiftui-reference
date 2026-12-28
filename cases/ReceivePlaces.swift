import Combine
import SwiftUI

struct Own: View {
    var body: some View {
        Text("own").onAppear { print("own appear") }.onReceive(Just(0)) { _ in print("own receive") }
    }
}

struct ReceivePlaces: View {
    @State private var count = 0
    var body: some View {
        VStack {
            Text("a").onReceive(Just(0)) { _ in print("a receive") }.onAppear { print("a appear") }
            Text("b").onAppear { print("b appear") }.onReceive(Just(0)) { _ in print("b receive") }
            Text("c").onReceive(Just(0)) { _ in print("c receive") }.task { print("c task") }
            Text("d").onChange(of: count, initial: true) { print("d change") }.onReceive(Just(0)) { _ in print("d receive") }
            Text("e").onReceive(Just(0)) { _ in print("e receive") }
            VStack { Text("f") }.onAppear { print("f appear") }.onReceive(Just(0)) { _ in print("f receive") }
            Own()
            if count >= 0 { Text("g").onAppear { print("g appear") }.onReceive(Just(0)) { _ in print("g receive") } }
            Button("Add") { count += 1 }
        }
        .onAppear { print("root appear") }
        .onReceive(Just(0)) { _ in print("root receive") }
    }
}
