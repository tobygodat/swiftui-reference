import SwiftUI

/// Pickers whose options are more than a text: what the closed picker shows, and what each style shows of an option.
struct LabelPicks: View {
    @State private var page = 0
    @State private var theme = 1
    @State private var other = 2

    var body: some View {
        switch page {
        case 0:
            VStack(spacing: 24) {
                Picker(selection: $theme) { labels } label: { Label("Theme", systemImage: "paintpalette") }.pickerStyle(.menu)
                Picker("Rows", selection: $theme) { rows }.pickerStyle(.menu)
                Picker("Images", selection: $theme) { images }.pickerStyle(.menu)
                Picker("Segments", selection: $theme) { labels }.pickerStyle(.segmented)
                Picker("Row segments", selection: $theme) { rows }.pickerStyle(.segmented)
                Picker("Wheel", selection: $theme) { labels }.pickerStyle(.wheel).frame(height: 120)
                next
            }
        case 1:
            Form {
                Picker("Theme", selection: $theme) { labels }
                Picker("Rows", selection: $theme) { rows }
                Picker("Linked", selection: $theme) { labels }.pickerStyle(.navigationLink)
                Picker("Inline", selection: $other) { labels }.pickerStyle(.inline)
                Picker("Inline rows", selection: $other) { rows }.pickerStyle(.inline)
                next
            }
        case 2:
            VStack(spacing: 24) {
                Picker(selection: $theme) { labels } label: { Label("Theme", systemImage: "paintpalette") }.pickerStyle(.menu).background(spot)
                next
            }
        case 3:
            VStack(spacing: 24) { Picker("Rows", selection: $theme) { rows }.pickerStyle(.menu).background(spot); next }
        default:
            NavigationStack {
                Form { Picker("Linked", selection: $theme) { labels }.pickerStyle(.navigationLink) }
            }
        }
    }

    private var spot: some View { Color.clear.accessibilityElement().accessibilityLabel("Closed picker") }
    private var next: some View { Button("Next") { page += 1 } }

    @ViewBuilder private var labels: some View {
        Label("Sunny", systemImage: "sun.max").tag(1)
        Label("Cloudy", systemImage: "cloud").tag(2)
        Label("Clear", systemImage: "moon").tag(3)
    }
    @ViewBuilder private var rows: some View {
        HStack { Image(systemName: "sun.max"); Text("Bright") }.tag(1)
        HStack { Circle().fill(.red).frame(width: 12, height: 12); Text("Red dot") }.tag(2)
        VStack(alignment: .leading) { Text("Upper"); Text("Lower") }.tag(3)
    }
    @ViewBuilder private var images: some View {
        Image(systemName: "sun.max").tag(1)
        Image(systemName: "cloud").tag(2)
    }
}
