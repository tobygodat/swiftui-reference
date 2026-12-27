import SwiftUI

// Labels line up their titles in a list, whatever the width of the icon.
struct SymbolList: View {
    func icon(_ name: String, _ label: String) -> some View { Image(systemName: name).accessibilityLabel(label) }

    var body: some View {
        List {
            Label { Text("Star") } icon: { icon("star.fill", "list star") }
            Label { Text("Chevron") } icon: { icon("chevron.right", "list chevron") }
            Label { Text("People") } icon: { icon("person.3.fill", "list people") }
            Label { Text("Large") } icon: { icon("star.fill", "list large star") }.font(.title)
            HStack { icon("star.fill", "stack star"); Text("Stack") }
            Section { Label { Text("Footnote") } icon: { icon("bell", "list bell") }.font(.footnote) } header: {
                Label { Text("Header") } icon: { icon("gear", "header gear") }
            }
        }
    }
}

@main struct SymbolListApp: App {
    var body: some Scene { WindowGroup { SymbolList() } }
}
