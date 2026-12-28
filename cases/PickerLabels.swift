import SwiftUI

struct Box: View {
    let name: String
    init(_ name: String) { self.name = name }
    var body: some View { Color.gray.accessibilityElement().accessibilityLabel(name) }
}

struct PickerLabels: View {
    @State private var size = 2
    @State private var maybe: Int?
    @State private var page = 0

    var body: some View {
        VStack(spacing: 10) {
            Text("size \(size) maybe \(maybe.map(String.init) ?? "nil")")
            Button("Next") { page += 1 }
            switch page {
            case 0:
                Picker(selection: $size, label: Text("Old label")) { options }.background(Box("a menu"))
                Picker(selection: $size) { options } label: { Label("New label", systemImage: "star") }.background(Box("b label"))
                Picker("Content", selection: $size, content: { options }).pickerStyle(.segmented).background(Box("c segmented"))
                Picker("Hidden", selection: $size) { options }.labelsHidden().background(Box("d hidden"))
                Picker("Tinted", selection: $size) { options }.tint(.red).background(Box("e tinted"))
                Picker("Off", selection: $size) { options }.disabled(true).background(Box("f off"))
                Picker("No match", selection: .constant(9)) { options }.background(Box("g no match"))
                Picker("Maybe", selection: $maybe) { Text("None").tag(Int?.none); Text("One").tag(Int?.some(1)) }.background(Box("h optional"))
                Picker("Wrong tags", selection: $maybe) { Text("First").tag(1); Text("Second").tag(2) }.background(Box("i plain tags"))
            case 1:
                Form {
                    Picker(selection: $size, label: Text("Old label")) { options }
                    Picker(selection: $size) { options } label: { Label("New label", systemImage: "star") }
                    Picker(selection: $size) { options } label: { Text("Title"); Text("Subtitle") }
                    Picker("Current", selection: $size) { options } currentValueLabel: { Text("Now \(size)") }
                    Picker("Parts", selection: $size) { Section("Few") { Text("Small").tag(1) }; Section("Many") { Text("Medium").tag(2); Text("Large").tag(3) } }.pickerStyle(.inline)
                }
            default:
                Picker("Icons", selection: $size) { Image(systemName: "star").tag(1); Image(systemName: "heart").tag(2) }.pickerStyle(.segmented).background(Box("j icons"))
                Picker("Uneven", selection: $size) { Text("A").tag(1); Text("Much longer words").tag(2); Text("Mid").tag(3) }.pickerStyle(.segmented).background(Box("k uneven"))
                Picker("Ideal", selection: $size) { options }.pickerStyle(.segmented).fixedSize().background(Box("l ideal"))
                Picker("Wheel", selection: $size) { options }.pickerStyle(.wheel).frame(height: 120).clipped().background(Box("m wheel"))
                Picker("Palette", selection: $size) { options }.pickerStyle(.palette).background(Box("n palette"))
            }
        }
        .onChange(of: size) { print("size \($0) to \($1)") }
        .onChange(of: maybe) { print("maybe \(String(describing: $0)) to \(String(describing: $1))") }
    }

    @ViewBuilder private var options: some View { Text("Small").tag(1); Text("Medium").tag(2); Text("Large").tag(3) }
}
