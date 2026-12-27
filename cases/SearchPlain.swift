import SwiftUI

/// The default place of a search field, which SearchForms does not show.
struct SearchPlain: View {
    @State private var query = ""
    private let names = ["Apple", "Pear", "Plum"]
    var body: some View {
        NavigationStack {
            List(names.filter { query.isEmpty || $0.localizedCaseInsensitiveContains(query) }, id: \.self) { Text($0) }
                .navigationTitle("Fruit")
        }
        .searchable(text: $query)
    }
}
