import SwiftUI

struct Row: View {
    let name: String
    var height = 44.0
    @State private var marked = false
    static var built = Set<String>()

    init(_ name: String, height: Double = 44) { self.name = name; self.height = height }

    var body: some View {
        let _ = Self.built.insert(name).inserted ? print("first body \(name)") : ()
        Button(marked ? "\(name) marked" : name) { marked = true }
            .frame(height: height)
            .onAppear { print("appear \(name)") }
            .onDisappear { print("~ disappear \(name)") }
    }
}

struct ListBuilds: View {
    @State private var page = 0

    var body: some View {
        ScrollViewReader { proxy in
            VStack(spacing: 0) {
                HStack {
                    Button("Next") { print("page \(page + 1)"); page += 1 }
                    Button("Go") { proxy.scrollTo("target", anchor: .center) }
                }.frame(height: 40)
                switch page {
                case 0:
                    List(0..<100, id: \.self) { Row("full \($0)") }
                case 1:
                    List {
                        ForEach(0..<30, id: \.self) { part in
                            Section("Part \(part)") {
                                ForEach(0..<3, id: \.self) { Row("part \(part) row \($0)", height: $0 == 1 ? 100 : 20) }
                            }
                        }
                        Text("Target").id("target")
                    }.frame(height: 400)
                case 2:
                    List {
                        ForEach(0..<5, id: \.self) { Row("tall \($0)", height: 300) }
                        Row("a"); Row("b"); Row("c"); Row("d"); Row("e"); Row("f"); Row("g"); Row("h")
                    }.listStyle(.plain).frame(height: 500)
                case 3:
                    Form {
                        Row("form a"); Row("form b"); Row("form c"); Row("form d"); Row("form e"); Row("form f")
                        ForEach(0..<20, id: \.self) { Row("form \($0)") }
                    }.frame(height: 300)
                default:
                    List {
                        VStack { ForEach(0..<20, id: \.self) { Row("inner \($0)") } }
                        ForEach(0..<20, id: \.self) { n in if n % 2 == 0 { Row("even \(n)") } }
                    }.listStyle(.plain).frame(height: 300)
                }
            }
        }
    }
}
