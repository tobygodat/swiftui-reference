import SwiftUI

struct Box: View {
    let name: String
    init(_ name: String) { self.name = name }
    var body: some View { Color.gray.accessibilityElement().accessibilityLabel(name) }
}

struct EmptyStates: View {
    @State private var page = 0
    var body: some View {
        VStack(spacing: 20) {
            Button("Next") { page += 1 }
            switch page {
            case 0:
                ContentUnavailableView("No Mail", systemImage: "tray", description: Text("New mail will show here."))
            case 1:
                ContentUnavailableView {
                    Label("Offline", systemImage: "wifi.slash")
                } description: {
                    Text("Check the connection and try again, or read what is saved on this phone.")
                } actions: {
                    Button("Retry") {}
                    Button("Saved") {}
                }
            case 2:
                ContentUnavailableView.search
            case 3:
                ContentUnavailableView.search(text: "Pears")
            default:
                ShareLink(item: "Hello")
                ShareLink("Send", item: "Hello")
                ShareLink(item: "Hello") { Text("Own label") }
                ShareLink(item: "Hello", preview: SharePreview("Hello"))
            }
        }
    }
}
