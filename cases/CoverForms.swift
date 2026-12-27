import SwiftUI
struct Page: View {
    let name: String
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        VStack { Text(name); Button("Close") { dismiss() } }
            .onAppear { print("appear \(name)") }.onDisappear { print("disappear \(name)") }
    }
}

struct CoverForms: View {
    @State private var cover = false
    @State private var popover = false
    var body: some View {
        VStack {
            Text("Root")
            Button("Cover") { cover = true }
            Button("Popover") { popover = true }.popover(isPresented: $popover) { Page(name: "popover") }
        }
        .fullScreenCover(isPresented: $cover, onDismiss: { print("cover dismissed") }) { Page(name: "cover") }
        .onAppear { print("root appear") }.onDisappear { print("root disappear") }
    }
}
