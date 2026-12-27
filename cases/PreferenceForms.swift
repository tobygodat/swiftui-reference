import SwiftUI
struct Sum: PreferenceKey {
    static let defaultValue = 0
    static func reduce(value: inout Int, nextValue: () -> Int) { value += nextValue() }
}
struct Longest: PreferenceKey {
    static let defaultValue = ""
    static func reduce(value: inout String, nextValue: () -> String) { let next = nextValue(); if next.count > value.count { value = next } }
}

struct PreferenceForms: View {
    @State private var hidden = false
    @State private var amount = 1
    @State private var dropped = false
    @State private var sum = -1
    @State private var passes = 0
    var body: some View {
        VStack {
            VStack {
                Text("hidden").preference(key: Sum.self, value: 5).hidden()
                if !hidden { Text("one").preference(key: Sum.self, value: amount) }
                Text("changed").preference(key: Sum.self, value: 10).transformPreference(Sum.self) { $0 *= 3 }
                VStack { Text("covered").preference(key: Sum.self, value: 1000) }.preference(key: Sum.self, value: 100)
                Text("over").overlay(Text("top").preference(key: Longest.self, value: "topmost"))
            }
            .onPreferenceChange(Sum.self) { print("sum \($0)"); sum = $0 }
            .overlayPreferenceValue(Longest.self) { Text("Longest \($0)") }
            VStack { if !dropped { Text("writer").preference(key: Longest.self, value: "written") } }
                .onPreferenceChange(Longest.self) { print("longest [\($0)]") }
            Text("Sum \(sum) passes \(passes)")
            Button("Hide") { hidden.toggle() }
            Button("Set") { amount = 2 }
            Button("Drop") { dropped.toggle() }
            Button("Same") { passes += 1 }
        }
    }
}
