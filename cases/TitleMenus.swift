import SwiftUI

/// What a title with a menu is called, where it is, and where its items open.
struct TitleMenus: View {
    @State private var kind = ""

    private var screen: some View { List { Text("row") }.navigationTitle("Title") }

    @ViewBuilder private var items: some View {
        Button("One") { print("one") }
        Button("Two") { print("two") }
    }

    var body: some View {
        switch kind {
        case "inline": NavigationStack { screen.navigationBarTitleDisplayMode(.inline).toolbar { ToolbarTitleMenu { items } } }
        case "large": NavigationStack { screen.navigationBarTitleDisplayMode(.large).toolbar { ToolbarTitleMenu { items } } }
        case "modifier": NavigationStack { screen.navigationBarTitleDisplayMode(.inline).toolbarTitleMenu { items } }
        case "modifier large": NavigationStack { screen.navigationBarTitleDisplayMode(.large).toolbarTitleMenu { items } }
        case "none": NavigationStack { screen.navigationBarTitleDisplayMode(.inline) }
        default: VStack { ForEach(["inline", "large", "modifier", "modifier large", "none"], id: \.self) { name in Button(name) { kind = name } } }
        }
    }
}
