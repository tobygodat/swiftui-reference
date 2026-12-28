import SwiftUI

/// Badges on tabs and on list rows.
struct Badges: View {
    @State private var count = 3
    var body: some View {
        TabView {
            List {
                Button("More") { count += 97 }
                Button("None") { count = 0 }
                Text("Inbox").badge(count)
                Text("Drafts").badge("New")
                Text("Sent").badge(Text("Old"))
                NavigationLink("Trash") { Text("Trash page") }.badge(count)
                Label("Junk", systemImage: "trash").badge(count)
            }
            .tabItem { Label("Mail", systemImage: "envelope") }.badge(count)
            Text("Second page").tabItem { Label("News", systemImage: "star") }.badge("New")
            Text("Third page").tabItem { Label("Plain", systemImage: "gear") }
        }
    }
}
