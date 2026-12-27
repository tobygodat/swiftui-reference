import SwiftUI

struct Row: View {
    let number: Int
    @State private var marked = false
    static var built = Set<Int>()

    var body: some View {
        let _ = Self.built.insert(number).inserted ? print("first body \(number)") : ()
        Button(marked ? "Row \(number) marked" : "Row \(number)") { marked = true }
            .onAppear { print("appear \(number)") }
            .onDisappear { print("~ disappear \(number)") }
    }
}

struct ListRows: View {
    @State private var numbers = Array(1...200)

    var body: some View {
        ScrollViewReader { proxy in
            VStack(spacing: 0) {
                HStack {
                    Button("Go to 100") { proxy.scrollTo(100, anchor: .top) }
                    Button("Go to 1") { proxy.scrollTo(1, anchor: .top) }
                    Button("Insert 0") { numbers.insert(0, at: 0) }
                }.frame(height: 40)
                List(numbers, id: \.self) { Row(number: $0) }
                    .listStyle(.plain)
                    .frame(height: 440)
            }
        }
    }
}
