import SwiftUI

/// Whether a tap on a link in a list opens its page while the list is being edited, and again afterwards.
struct EditLinks: View {
    @State private var kind = ""
    @State private var names = ["Ada", "Bo", "Cy"]

    private func page(_ name: String) -> some View {
        Text("page of \(name)").navigationTitle(name).onAppear { print("opens \(name)") }.onDisappear { print("closes \(name)") }
    }

    @ViewBuilder private var rows: some View {
        ForEach(names, id: \.self) { name in
            if kind == "values" { NavigationLink(name, value: name) } else { NavigationLink(name) { page(name) } }
        }
        .onDelete { names.remove(atOffsets: $0); print("delete") }
        if kind == "values" { NavigationLink("Fixed", value: "Fixed") } else { NavigationLink("Fixed") { page("Fixed") } }
        Button("Button") { print("button") }
    }

    var body: some View {
        if kind.isEmpty {
            VStack { ForEach(["links", "values"], id: \.self) { name in Button("Show \(name)") { kind = name } } }
        } else {
            NavigationStack {
                List { rows }.navigationTitle("List").navigationBarTitleDisplayMode(.inline).toolbar { EditButton() }
                    .navigationDestination(for: String.self) { page($0) }
            }
        }
    }
}
