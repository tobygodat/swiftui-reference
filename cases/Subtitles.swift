import SwiftUI

/// Where the subtitle of a screen stands.
struct Subtitles: View {
    @State private var page = 0

    var next: some View { Button("Next") { page += 1 } }

    var body: some View {
        switch page {
        case 0:
            NavigationStack {
                List { next; ForEach(0..<30) { Text("Row \($0)") } }
                    .navigationTitle("Large").navigationSubtitle("Below large")
            }
        case 1:
            NavigationStack {
                List { next }.navigationTitle("Inline").navigationSubtitle("Below inline").navigationBarTitleDisplayMode(.inline)
            }
        case 2:
            NavigationStack {
                List { next }.navigationTitle("Title").navigationSubtitle(Text("A much longer subtitle that needs all of the room it can get").bold())
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Save") {} } }
            }
        case 3:
            NavigationStack { List { next }.navigationSubtitle("Alone") }
        default:
            NavigationStack {
                List { NavigationLink("Open") { Text("Inside").navigationTitle("Deeper").navigationSubtitle("Below deeper") } }
                    .navigationTitle("Outer").navigationSubtitle("")
            }
        }
    }
}
