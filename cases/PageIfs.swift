import SwiftUI

/// Which views in a paged `TabView` count as pages, when some rows of a `ForEach` are left out by `if`.
struct PageIfs: View {
    @State private var some = [false, true, false, true, true]
    var body: some View {
        VStack {
            Button("Show first") { some[0].toggle() }
            TabView {
                ForEach(0..<5) { index in if some[index] { Text("Page \(index)").onAppear { print("page \(index) appears") } } }
            }
            .tabViewStyle(.page(indexDisplayMode: .always)).frame(height: 200)
            TabView {
                if some[0] { Text("Left out").tabItem { Text("Out") } }
                EmptyView()
                Text("Inside").tabItem { Text("In") }
            }
        }
    }
}
