import SwiftUI

struct Box: View {
    let name: String
    init(_ name: String) { self.name = name }
    var body: some View { Color.gray.accessibilityElement().accessibilityLabel(name) }
}

struct SliderForms: View {
    @State private var plain = 0.25
    @State private var ranged = 40.0
    @State private var stepped = 3.4
    @State private var outside = 12.0
    @State private var float: Float = 0.5
    @State private var tens = 0.0
    @State private var page = 0

    var body: some View {
        VStack(spacing: 12) {
            Button("Next") { page += 1 }
            switch page {
            case 0:
                Text("Plain \(plain)")
                Slider(value: $plain) { Text("Volume") } onEditingChanged: { print("plain editing \($0) at \(plain)") }.background(Box("a plain"))
                Text("Ranged \(ranged)")
                Slider(value: $ranged, in: 0...80).accessibilityLabel("Heat").background(Box("b ranged"))
                Text("Stepped \(stepped)")
                Slider(value: $stepped, in: 0...10, step: 2) { Text("Speed") } onEditingChanged: { print("stepped editing \($0)") }
                Text("Tens \(tens)")
                Slider(value: $tens, in: 5...50, step: 10) { Text("Tens") }
                Text("Outside \(outside)")
                Slider(value: $outside, in: 0...10) { Text("Far") }
                Text("Float \(float)")
                Slider(value: $float) { Text("Float") }
            default:
                Slider(value: $ranged, in: 0...80) { Text("Labels") } minimumValueLabel: { Text("0") } maximumValueLabel: { Text("80") }.background(Box("c labels"))
                Slider(value: $ranged, in: 0...80).frame(width: 120).background(Box("d narrow"))
                Slider(value: $ranged, in: 0...80).fixedSize().background(Box("e ideal"))
                HStack { Text("Row"); Slider(value: $ranged, in: 0...80).background(Box("f in a row")) }
                Slider(value: $ranged, in: 0...80).disabled(true).background(Box("g off"))
                Slider(value: $ranged, in: 0...80).padding().background(Box("h padded"))
            }
        }
        .onChange(of: stepped) { print("stepped \($0) to \($1)") }
        .onChange(of: plain) { print("plain \($0) to \($1)") }
    }
}
