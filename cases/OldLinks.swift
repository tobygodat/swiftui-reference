import SwiftUI

struct Page: View {
    let name: String
    @Environment(\.presentationMode) private var mode
    init(_ name: String) { self.name = name }
    var body: some View {
        VStack {
            Text("Page \(name)")
            Text("presented \(mode.wrappedValue.isPresented)")
            Button("Leave") { mode.wrappedValue.dismiss() }
        }.navigationBarTitle(Text("Title \(name)"), displayMode: .inline)
            .onAppear(perform: { print("\(name) appears") }).onDisappear(perform: { print("\(name) goes") })
    }
}

/// The older ways to open a page, and the older title and navigation style.
struct OldLinks: View {
    @State private var isActive = false
    @State private var picked: Int?
    var body: some View {
        NavigationView {
            VStack(spacing: 12) {
                NavigationLink(destination: Page("plain")) { Text("Plain link") }
                NavigationLink("Text link", destination: Page("text"))
                NavigationLink(destination: Page("active"), isActive: $isActive) { Text("Active link") }
                NavigationLink(destination: Page("one"), tag: 1, selection: $picked) { Text("Tag one") }
                NavigationLink(destination: Page("two"), tag: 2, selection: $picked) { Text("Tag two") }
                Button("Set active") { isActive = true }
                Button("Pick two") { picked = 2 }
                Text("active \(isActive) picked \(picked.map(String.init) ?? "nil")")
            }.navigationBarTitle("Home", displayMode: .automatic)
        }.navigationViewStyle(StackNavigationViewStyle())
    }
}
