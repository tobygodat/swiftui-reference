import SwiftUI

/// Where buttons stand beside fixed and flexible spacers, at the top and in the bottom bar, without and with tabs.
struct ToolbarSpaces: View {
    @State private var page = 0

    var body: some View {
        if page < 8 {
            screen
        } else {
            TabView { Tab("One", systemImage: "1.circle") { screen }; Tab("Two", systemImage: "2.circle") { Text("Other") } }
        }
    }

    private var screen: some View {
        NavigationStack {
            Button("Next") { page += 1 }
                .navigationTitle("Page \(page)").navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    switch page {
                    case 0: star(.topBarTrailing); heart(.topBarTrailing)
                    case 1: star(.topBarTrailing); ToolbarSpacer(.fixed, placement: .topBarTrailing); heart(.topBarTrailing)
                    case 2: words(.topBarTrailing); ToolbarSpacer(.fixed, placement: .topBarTrailing); heart(.topBarTrailing)
                    case 3: star(.topBarTrailing); ToolbarSpacer(.flexible, placement: .topBarTrailing); heart(.topBarTrailing)
                    case 4, 8: star(.bottomBar); heart(.bottomBar)
                    case 5, 9: star(.bottomBar); ToolbarSpacer(.fixed, placement: .bottomBar); heart(.bottomBar)
                    case 6, 10: star(.bottomBar); ToolbarSpacer(.flexible, placement: .bottomBar); heart(.bottomBar)
                    default: ToolbarSpacer(placement: .bottomBar); star(.bottomBar); ToolbarSpacer(.fixed, placement: .bottomBar); words(.bottomBar)
                    }
                }
        }
    }

    private func star(_ place: ToolbarItemPlacement) -> some ToolbarContent { ToolbarItem(placement: place) { Button("Star", systemImage: "star") {} } }
    private func heart(_ place: ToolbarItemPlacement) -> some ToolbarContent { ToolbarItem(placement: place) { Button("Heart", systemImage: "heart") {} } }
    private func words(_ place: ToolbarItemPlacement) -> some ToolbarContent { ToolbarItem(placement: place) { Button("Words") {} } }
}
