import SwiftUI

/// The size of a sheet on an iPhone with each `presentationSizing`, and of one that sizes itself.
struct SheetSizings: View {
    @State private var shown = ""

    var body: some View {
        VStack(spacing: 8) {
            Button("Plain") { shown = "plain" }.sheet(isPresented: open("plain")) { inside("plain") }
            Button("Automatic") { shown = "automatic" }.sheet(isPresented: open("automatic")) { inside("automatic").presentationSizing(.automatic) }
            Button("Page") { shown = "page" }.sheet(isPresented: open("page")) { inside("page").presentationSizing(.page) }
            Button("Form") { shown = "form" }.sheet(isPresented: open("form")) { inside("form").presentationSizing(.form) }
            Button("Fitted") { shown = "fitted" }.sheet(isPresented: open("fitted")) { inside("fitted").presentationSizing(.fitted) }
            Button("Sticky") { shown = "sticky" }.sheet(isPresented: open("sticky")) { inside("sticky").presentationSizing(.form.fitted(horizontal: false, vertical: true)) }
            Button("Fixed") { shown = "fixed" }.sheet(isPresented: open("fixed")) { inside("fixed").presentationSizing(.fitted.sticky(vertical: true)) }
            Button("Medium") { shown = "medium" }.sheet(isPresented: open("medium")) { inside("medium").presentationDetents([.medium]).presentationSizing(.fitted) }
        }
    }

    private func inside(_ name: String) -> some View {
        VStack { Text("In \(name)"); Button("Close") { shown = "" } }
            .frame(width: 240, height: 80)
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { print(name, "at", $0.minX, $0.minY, $0.width, $0.height) }
            .background { GeometryReader { place in Color.clear.onAppear { print(name, "safe area", place.safeAreaInsets.top, place.safeAreaInsets.bottom) } } }
    }

    private func open(_ name: String) -> Binding<Bool> { Binding(get: { shown == name }, set: { if !$0 { shown = "" } }) }
}
