import SwiftUI

struct Row: View {
    let name: String
    @State private var count = 0

    var body: some View {
        Text("\(name) \(count)")
            .onAppear { print("appear \(name)") }
            .onDisappear { print("disappear \(name)") }
        Button("Add \(name)") { count += 1 }
    }
}

struct ForEachReorder: View {
    @State private var names = ["x", "y", "z"]

    var body: some View {
        VStack {
            Button("Reverse") { names.reverse() }
            Button("Insert") { names.insert("w", at: 0) }
            Button("Remove y") { names.removeAll { $0 == "y" } }
            Button("Append y") { names.append("y") }
            Text("By name")
            ForEach(names, id: \.self) { Row(name: $0) }
            Text("By index")
            ForEach(names.indices, id: \.self) { Row(name: "i-" + (names.indices.contains($0) ? names[$0] : "gone")) }
        }
    }
}
