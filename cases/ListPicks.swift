import SwiftUI

struct ListPicks: View {
    @State private var page = 0
    @State private var one: Int?
    @State private var many = Set<Int>()
    @State private var log = "none"

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Text("one \(one ?? -1) many \(many.sorted().map(String.init).joined(separator: ",")) \(log)")
                HStack { Button("Next") { page += 1 }; Button("Set 2") { one = 2; many = [2] } }
                switch page {
                case 0: List(0..<4, id: \.self, selection: $one) { Text("row \($0)") }
                case 1: List(0..<4, id: \.self, selection: $many) { Text("row \($0)") }
                case 2:
                    List(selection: $one) {
                        Text("tag 1").tag(1); Text("tag 2").tag(2); Text("no tag"); Text("own id").id(3)
                        Button("button") { log = "button" }.tag(4)
                        NavigationLink("link") { Text("linked") }.tag(5)
                        Text("optional").tag(Optional(6))
                    }
                default: List(0..<4, id: \.self) { Text("row \($0)") }
                }
            }.toolbar { EditButton() }
        }
    }
}
