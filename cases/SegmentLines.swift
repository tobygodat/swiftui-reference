import SwiftUI

/// Where the line below each row of a list starts and ends, with segmented pickers and a date picker among the rows.
struct SegmentLines: View {
    @State private var kind = 0
    @State private var born = Date(timeIntervalSince1970: 1_000_000_000)

    var body: some View {
        List {
            Section {
                Text("Above")
                Picker("Kind", selection: $kind) {
                    ForEach(Array(["One", "Two", "Three"].enumerated()), id: \.offset) { Text($1).tag($0) }
                }
                .pickerStyle(.segmented)
                Text("Between")
                Picker("Sign", selection: $kind) {
                    ForEach(Array(["star", "heart", "bell"].enumerated()), id: \.offset) { Image(systemName: $1).tag($0) }
                }
                .pickerStyle(.segmented)
                Text("Below")
            }
            Section {
                DatePicker("Born", selection: $born, displayedComponents: .date)
                Button("Save") {}
            }
        }
    }
}
