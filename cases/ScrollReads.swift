import SwiftUI

struct ScrollReads: View {
    @State private var page = 0

    var body: some View {
        ScrollViewReader { proxy in
            VStack(spacing: 0) {
                HStack {
                    Button("Next") { page += 1 }
                    Button("Show") { proxy.scrollTo(20) }
                    Button("Top") { proxy.scrollTo(20, anchor: .top) }
                    Button("Center") { proxy.scrollTo(20, anchor: .center) }
                    Button("Bottom") { proxy.scrollTo(20, anchor: .bottom) }
                }.frame(height: 30)
                HStack {
                    Button("First") { proxy.scrollTo(0) }
                    Button("Last") { withAnimation { proxy.scrollTo(39, anchor: .top) } }
                    Button("Near") { proxy.scrollTo(22) }
                    Button("Missing") { proxy.scrollTo(99) }
                }.frame(height: 30)
                switch page {
                case 0: ScrollView { VStack(spacing: 0) { rows } }.frame(height: 200)
                case 1: ScrollView { LazyVStack(spacing: 0) { rows } }.frame(height: 200)
                case 2: List { rows }.listStyle(.plain).frame(height: 200)
                case 3: List { rows }.frame(height: 200)
                default:
                    ScrollView(.horizontal) { HStack(spacing: 0) { ForEach(0..<40, id: \.self) { Text("r \($0)").frame(width: 60) } } }.frame(height: 200)
                }
            }
        }
    }

    var rows: some View { ForEach(0..<40, id: \.self) { Text("r \($0)").frame(height: 30) } }
}
