import SwiftUI

/// Where the scopes of a search stand, and when they show.
struct SearchScopes: View {
    @State private var page = 0
    @State private var text = ""
    @State private var scope = "All"

    @ViewBuilder var scopes: some View { ForEach(["All", "Stores", "Items"], id: \.self) { Text($0).tag($0) } }

    var list: some View {
        List { Text("Scope \(scope)"); Text("Text \(text)"); Button("Next") { page += 1 } }.navigationTitle("Search")
    }

    var body: some View {
        switch page {
        case 0:
            NavigationStack { list.searchable(text: $text, prompt: "Find").searchScopes($scope, activation: .onSearchPresentation) { scopes } }
        case 1:
            NavigationStack { list.searchable(text: $text, prompt: "Find").searchScopes($scope) { scopes } }
        default:
            NavigationStack {
                list.searchable(text: $text, placement: .navigationBarDrawer(displayMode: .always), prompt: "Find")
                    .searchScopes($scope, activation: .onSearchPresentation) { scopes }
            }
        }
    }
}
