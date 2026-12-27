import SwiftUI

struct Total: PreferenceKey {
    static let defaultValue = 0
    static func reduce(value: inout Int, nextValue: () -> Int) { value += nextValue() }
}

struct Names: PreferenceKey {
    static let defaultValue: [String] = []
    static func reduce(value: inout [String], nextValue: () -> [String]) { value += nextValue() }
}

struct Last: PreferenceKey {
    static let defaultValue = "default"
    static func reduce(value: inout String, nextValue: () -> String) { value = nextValue() }
}

struct Writer: View {
    let name: String, amount: Int
    var body: some View {
        Text(name)
            .preference(key: Total.self, value: amount)
            .preference(key: Names.self, value: [name])
            .preference(key: Last.self, value: name)
    }
}

struct Preferences: View {
    @State private var extra = false
    @State private var total = -1
    @State private var names: [String] = []
    @State private var last = ""

    var body: some View {
        VStack {
            VStack {
                Writer(name: "one", amount: 1)
                HStack {
                    Writer(name: "two", amount: 2)
                    Text("silent")
                }
                if extra { Writer(name: "ten", amount: 10) }
                Text("covered").background(Writer(name: "behind", amount: 100))
            }
            .onPreferenceChange(Total.self) { value in print("total \(value)"); total = value }
            .onPreferenceChange(Names.self) { value in print("names \(value)"); names = value }
            .onPreferenceChange(Last.self) { value in print("last \(value)"); last = value }
            Text("Total \(total)")
            Text("Names \(names.joined(separator: ","))")
            Text("Last \(last)")
            Button("Extra") { extra.toggle() }
            Text("Outer over inner")
                .preference(key: Last.self, value: "inner")
                .preference(key: Last.self, value: "outer")
                .onPreferenceChange(Last.self) { print("nested \($0)") }
            Text("No writer").onPreferenceChange(Total.self) { print("no writer \($0)") }
        }
    }
}
