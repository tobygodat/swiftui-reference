import SwiftUI

struct Item: Identifiable { let id: String }

struct Inside: View {
    let name: String
    @Environment(\.dismiss) private var dismiss
    @Environment(\.isPresented) private var isPresented
    var body: some View {
        VStack { Text("In \(name)"); Text("presented \(isPresented)"); Button("Close") { dismiss() } }
            .onAppear { print("\(name) appears") }.onDisappear { print("\(name) goes") }
    }
}

/// The drag indicator, background and dismissal of a sheet, and the two forms of a full screen cover.
struct SheetOptions: View {
    @State private var shown = ""
    @State private var item: Item?
    var body: some View {
        VStack(spacing: 8) {
            Button("Shown") { shown = "indicator" }.sheet(isPresented: open("indicator"), onDismiss: { print("dismissed") }) { Inside(name: "indicator").presentationDetents([.medium]).presentationDragIndicator(.visible) }
            Button("Hidden") { shown = "hidden" }.sheet(isPresented: open("hidden")) { Inside(name: "hidden").presentationDetents([.medium, .large]).presentationDragIndicator(.hidden) }
            Button("Two sizes") { shown = "sizes" }.sheet(isPresented: open("sizes")) { Inside(name: "sizes").presentationDetents([.medium, .large]) }
            Button("Stuck") { shown = "stuck" }.sheet(isPresented: open("stuck")) { Inside(name: "stuck").interactiveDismissDisabled() }
            Button("Clear") { shown = "clear" }.sheet(isPresented: open("clear")) { Inside(name: "clear").presentationDetents([.height(300)]).presentationBackground(.clear) }
            Button("Colored") { shown = "colored" }.sheet(isPresented: open("colored")) { Inside(name: "colored").presentationDetents([.height(300)]).presentationBackground(.green) }
            Button("Popover") { shown = "popover" }.popover(isPresented: open("popover")) { Inside(name: "popover").frame(width: 200, height: 120).presentationCompactAdaptation(.popover) }
            Button("Plain popover") { shown = "adapted" }.popover(isPresented: open("adapted")) { Inside(name: "adapted") }
            Button("Cover") { shown = "cover" }.fullScreenCover(isPresented: open("cover"), content: { Inside(name: "cover") })
            Button("Cover item") { item = Item(id: "nine") }.fullScreenCover(item: $item) { Inside(name: "cover \($0.id)") }
            Text("state \(shown)")
        }.frame(maxWidth: .infinity, maxHeight: .infinity).background(.white)
    }
    private func open(_ name: String) -> Binding<Bool> { Binding(get: { shown == name }, set: { if !$0 { shown = "" } }) }
}
