import SwiftUI

/// Bar buttons whose label has a size, a padding or a background of its own.
struct BarLabels: View {
    @State private var page = 0

    var pill: some View { Text("Save").bold().foregroundColor(.white).padding(10).background(Color.green).frame(height: 30).cornerRadius(15) }

    @ToolbarContentBuilder var items: some ToolbarContent {
        ToolbarItem(placement: .navigationBarTrailing) {
            switch page {
            case 0: Button {} label: { pill }
            case 1: Button {} label: { Image(systemName: "plus").foregroundColor(.white).padding(8).background(Circle().fill(Color.green)) }
            case 2: Button {} label: { Image(systemName: "plus").frame(width: 60, height: 60) }
            case 3: Button {} label: { Text("Wide").padding(.horizontal, 20) }
            case 4: Button("Outer") {}.padding(.horizontal, 20)
            case 5: Button("Tinted") {}.background(Color.green)
            case 6: pill
            default: Button {} label: { pill }.buttonStyle(.plain)
            }
        }
    }

    var body: some View {
        NavigationStack {
            VStack { Text("Page \(page)"); Button("Next") { page += 1 } }
                .background(Color.yellow.frame(width: 2000, height: 2000))
                .navigationTitle("Title").navigationBarTitleDisplayMode(.inline)
                .toolbar { items }
        }
    }
}
