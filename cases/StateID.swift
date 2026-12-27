import SwiftUI

struct Tally: View {
    @State private var count = 0

    var body: some View {
        Text("Count \(count)")
        Button("Add") { count += 1 }
    }
}

struct StateID: View {
    @State private var id = 1

    var body: some View {
        VStack {
            Text("ID \(id)")
            Button("Use 1") { id = 1 }
            Button("Use 2") { id = 2 }
            VStack { Tally() }.id(id)
        }
    }
}
