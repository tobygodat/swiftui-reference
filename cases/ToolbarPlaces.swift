import SwiftUI

struct ToolbarPlaces: View {
    @State private var log = "none"
    @State private var title = "Named"
    @State private var hidden = false
    var body: some View {
        TabView {
            NavigationStack {
                VStack {
                    Text("Log \(log), \(title)")
                    Button("Hide tabs") { hidden.toggle() }
                    NavigationLink("Titled") {
                        Text("Titled body").navigationTitle($title).navigationBarTitleDisplayMode(.inline)
                            .toolbar { ToolbarTitleMenu { Button("From title") { log = "title" } } }
                    }
                    NavigationLink("Grouped") {
                        Text("Grouped body").navigationTitle("Groups").toolbar {
                            ToolbarItemGroup(placement: .topBarTrailing) { Button("G1") {}; Button("G2") {} }
                            ToolbarSpacer(.fixed, placement: .topBarTrailing)
                            ToolbarItem(placement: .topBarTrailing) { Button("G3") {} }
                            ToolbarItemGroup(placement: .bottomBar) { Button("B1") {}; Spacer(); Button("B2") {} }
                        }
                    }
                }
                .navigationTitle("Places")
                .toolbar(hidden ? .hidden : .visible, for: .tabBar)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) { Button("Lead") { log = "lead" } }
                    ToolbarItem(placement: .navigationBarTrailing) { Button("Trail") { log = "trail" } }
                    ToolbarItem(placement: .secondaryAction) { Button("Second") { log = "second" } }
                    ToolbarItem(placement: .navigation) { Button("Nav") { log = "nav" } }
                }
            }
            .tabItem { Label("First", systemImage: "1.circle") }
            Text("Other").tabItem { Label("Last", systemImage: "2.circle") }
        }
    }
}
