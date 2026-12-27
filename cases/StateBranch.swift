import SwiftUI

struct Tally: View {
    let name: String
    @State private var count = 0

    var body: some View {
        Text("\(name) \(count)")
        Button("Add \(name)") { count += 1 }
    }
}

struct StateBranch: View {
    @State private var other = false

    var body: some View {
        VStack {
            Button("Switch") { other.toggle() }
            if other { Tally(name: "branch") } else { Tally(name: "branch") }
            Tally(name: other ? "renamed" : "same")
            if other { Tally(name: "optional") }
        }
    }
}
