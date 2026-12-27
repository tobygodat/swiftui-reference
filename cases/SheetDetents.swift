import SwiftUI

struct Page: View {
    let name: String
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        VStack(spacing: 0) {
            Text(name)
            Color.blue.accessibilityElement().accessibilityLabel("Fill")
            Button("Close") { dismiss() }
        }
    }
}

struct SheetDetents: View {
    @State private var medium = false
    @State private var fraction = false
    @State private var height = false
    @State private var both = false
    var body: some View {
        VStack {
            Button("Medium") { medium = true }.sheet(isPresented: $medium) { Page(name: "medium").presentationDetents([.medium]) }
            Button("Fraction") { fraction = true }.sheet(isPresented: $fraction) { Page(name: "fraction").presentationDetents([.fraction(0.3)]) }
            Button("Height") { height = true }.sheet(isPresented: $height) { Page(name: "height").presentationDetents([.height(200)]) }
            Button("Both") { both = true }.sheet(isPresented: $both) { Page(name: "both").presentationDetents([.large, .medium]) }
        }
    }
}
