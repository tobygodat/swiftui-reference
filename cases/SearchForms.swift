import SwiftUI

struct Results: View {
    @Environment(\.isSearching) private var isSearching
    @Environment(\.dismissSearch) private var dismissSearch
    let names: [String]
    var body: some View {
        List {
            Text(isSearching ? "Searching" : "Browsing")
            ForEach(names, id: \.self) { Text($0) }
            Button("Stop") { dismissSearch() }
        }
    }
}

struct SearchForms: View {
    @State private var query = ""
    private let names = ["Apple", "Pear", "Plum"]
    var body: some View {
        NavigationStack {
            Results(names: query.isEmpty ? names : names.filter { $0.localizedCaseInsensitiveContains(query) })
                .navigationTitle("Fruit")
                .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Find fruit")
                .onSubmit(of: .search) { print("submitted \(query)") }
                .onChange(of: query) { print("query \(query)") }
        }
    }
}
