import Combine
import SwiftUI

struct Amount: PreferenceKey {
    static let defaultValue = 0
    static func reduce(value: inout Int, nextValue: () -> Int) { value += nextValue() }
}

struct Leaf: View {
    let name: String, value: Int
    var body: some View {
        Text("\(name) \(value)")
            .preference(key: Amount.self, value: value)
            .task { print("task \(name)") }
            .onChange(of: value, initial: true) { print("change \(name) \(value)") }
            .onPreferenceChange(Amount.self) { print("preference \(name) \($0)") }
            .onReceive(Just(value)) { print("receive \(name) \($0)") }
            .onAppear { print("appear \(name)") }
    }
}

struct EffectOrder: View {
    @State private var value = 1
    var body: some View {
        VStack {
            Leaf(name: "first", value: value)
            Leaf(name: "second", value: value * 10)
            Button("Add") { value += 1 }
        }
        .onAppear { print("appear parent") }
        .onPreferenceChange(Amount.self) { print("preference parent \($0)") }
        .onChange(of: value, initial: true) { print("change parent \(value)") }
        .onReceive(Just(value)) { print("receive parent \($0)") }
        .task { print("task parent") }
    }
}
