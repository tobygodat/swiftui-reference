import SwiftUI

struct PickerStyles: View {
    @State private var size = 2
    @State private var step = 0
    var body: some View {
        VStack(spacing: 10) {
            Text("size \(size) step \(step)")
            Button("Next") { step += 1 }
            switch step {
            case 0: picker.pickerStyle(SegmentedPickerStyle())
            case 1: picker.pickerStyle(.menu)
            case 2: picker.pickerStyle(.inline)
            case 3: picker.pickerStyle(.wheel)
            case 4: VStack { picker; picker }.pickerStyle(.segmented)
            case 5: Form { picker.pickerStyle(.segmented); picker.pickerStyle(.menu); picker.pickerStyle(.inline) }
            default: HStack { Text("Beside"); picker.pickerStyle(.segmented).frame(width: 200) }
            }
        }
        .padding()
        .onChange(of: size) { print("size \(size)") }
    }
    private var picker: some View {
        Picker("Size", selection: $size) { Text("Small").tag(1); Text("Medium").tag(2); Text("Extra large").tag(3) }
    }
}
