import SwiftUI

/// The colors behind lists and forms. The steps read them from the screen.
struct ListGrounds: View {
    @State private var page = 0
    var body: some View {
        VStack(spacing: 0) {
            Button("Next") { page += 1 }.frame(height: 30)
            switch page {
            case 0: List { rows }.background(.yellow)
            case 1: List { rows }.scrollContentBackground(.hidden).background(.yellow)
            case 2: Form { rows }.scrollContentBackground(.hidden).background(.yellow)
            case 3: List { rows }.listStyle(.plain).scrollContentBackground(.hidden).background(.yellow)
            case 4: List { rows.listRowBackground(Color.green) }.scrollContentBackground(.hidden)
            case 5: List { rows }.listStyle(GroupedListStyle()).scrollContentBackground(.visible).background(.yellow)
            default: List { rows }.listStyle(InsetGroupedListStyle())
            }
        }
    }
    @ViewBuilder private var rows: some View { Text("Row"); Text("Second") }
}
