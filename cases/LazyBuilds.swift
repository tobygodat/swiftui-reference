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
            .onAppear { print("~ appear \(name)") }
            .onDisappear { print("~ disappear \(name)") }
    }
}

struct LazyBuilds: View {
    @State private var page = 0
    @State private var numbers = Array(0..<100)

    var body: some View {
        ScrollViewReader { proxy in
            VStack(spacing: 0) {
                HStack {
                    Button("Next") { print("page \(page + 1)"); page += 1 }
                    Button("Go") { proxy.scrollTo("target", anchor: .top) }
                    Button("Top") { proxy.scrollTo("first", anchor: .top) }
                    Button("Drop") { numbers.removeFirst() }
                }.frame(height: 40)
                switch page {
                case 0:
                    ScrollView {
                        LazyVStack(spacing: 0) {
                            Color.gray.frame(height: 50).id("first")
                            ForEach(numbers, id: \.self) { Row("v \($0)", height: 50) }
                            Text("Target").id("target")
                        }
                    }.frame(height: 220)
                case 1:
                    ScrollView(.horizontal) {
                        LazyHStack(spacing: 10) { ForEach(0..<40, id: \.self) { Row("h \($0)", height: 30).frame(width: 90) } }
                    }.frame(height: 100)
                case 2:
                    ScrollView {
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 3), spacing: 10) {
                            ForEach(0..<60, id: \.self) { Row("g \($0)", height: 40) }
                        }
                    }.frame(height: 200)
                case 3:
                    ScrollView {
                        Text("Above").frame(height: 100)
                        LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders]) {
                            ForEach(0..<10, id: \.self) { part in
                                Section { ForEach(0..<4, id: \.self) { Row("s \(part) \($0)", height: 40) } } header: { Text("Head \(part)").frame(height: 30) }
                            }
                        }
                        Row("after", height: 40)
                    }.frame(height: 200)
                case 4:
                    LazyVStack(spacing: 0) { ForEach(0..<30, id: \.self) { Row("bare \($0)", height: 50) } }.frame(height: 200, alignment: .top)
                default:
                    ScrollView { LazyVStack(spacing: 0) { VStack(spacing: 0) { ForEach(0..<12, id: \.self) { Row("n \($0)", height: 50) } } } }.frame(height: 200)
                }
            }
        }
    }
}
