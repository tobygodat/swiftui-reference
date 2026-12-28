import SwiftUI

struct ContextMenus: View {
    @State private var last = "none"
    @State private var isOn = false
    @State private var isEmpty = true

    var body: some View {
        VStack(spacing: 24) {
            Text("Last \(last)")
            Text("Card").padding().background(.yellow)
                .onTapGesture { last = "tapped" }
                .contextMenu {
                    Button("Copy", systemImage: "doc.on.doc") { last = "copied" }
                    Button { last = "shared" } label: { Label("Share", systemImage: "square.and.arrow.up") }
                    Divider()
                    Toggle("Loud", isOn: $isOn)
                    Menu("More") { Button("Deep") { last = "deep" } }
                    Button("Delete", role: .destructive) { last = "deleted" }
                }
            Button("Plain") { last = "pressed" }.contextMenu(menuItems: { Button("Rename") { last = "renamed" } })
            Text("Shown").contextMenu { Button("Open") { last = "opened" } } preview: { Text("Preview text").frame(width: 180, height: 90).onAppear { print("preview appears") } }
            Text("Nothing").contextMenu { if !isEmpty { Button("Never") {} } }
            Text("Loud \(isOn ? "yes" : "no")")
        }
    }
}
