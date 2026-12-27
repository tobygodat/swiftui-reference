import SwiftUI

struct Page: View {
    let name: String
    @Environment(\.presentationMode) private var mode
    init(_ name: String) { self.name = name }
    var body: some View {
        VStack { Text("Page \(name)"); Button("Dismiss") { mode.wrappedValue.dismiss() } }
            .navigationBarTitle(name)
            .onAppear { print("appear \(name)") }
            .onDisappear { print("disappear \(name)") }
    }
}

struct NavOld: View {
    @State private var active = false
    @State private var chosen: Int?

    var body: some View {
        NavigationView {
            VStack {
                Text("active \(active) chosen \(chosen ?? 0)")
                Button("Activate") { active = true }
                Button("Choose 2") { chosen = 2 }
                NavigationLink(destination: Page("Active"), isActive: $active) { Text("Active link") }
                NavigationLink("One", destination: Page("One"), tag: 1, selection: $chosen)
                NavigationLink(destination: Page("Two"), tag: 2, selection: $chosen) { Text("Two") }
                NavigationLink(destination: Page("Plain")) { Text("Plain") }
                NavigationLink(destination: Page("Empty"), isActive: .constant(false)) { EmptyView() }
            }
            .navigationBarTitle("Old", displayMode: .inline)
            .navigationBarItems(leading: Button("Lead") { print("lead") }, trailing: HStack { Button("Trail") { print("trail") } })
        }
        .navigationViewStyle(.stack)
    }
}
