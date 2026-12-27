import SwiftUI

struct Box: View {
    let name: String
    init(_ name: String) { self.name = name }
    var body: some View { Color.gray.accessibilityElement().accessibilityLabel(name) }
}

struct DateForms: View {
    @State private var date = Date(timeIntervalSince1970: 1_790_000_000)  // 2026-09-21 14:13:20 UTC
    @State private var color = Color.red
    @State private var page = 0
    @State private var secret = ""
    @State private var long = "Some words"

    var body: some View {
        VStack(spacing: 12) {
            Button("Next") { page += 1 }
            Text("\(date.timeIntervalSince1970)")
            switch page {
            case 0:
                DatePicker("Both", selection: $date).background(Box("a both"))
                DatePicker("Day", selection: $date, displayedComponents: .date).background(Box("b day"))
                DatePicker("Time", selection: $date, displayedComponents: .hourAndMinute).background(Box("c time"))
                DatePicker("Hidden", selection: $date, displayedComponents: .date).labelsHidden().background(Box("d hidden label"))
                DatePicker("Limited", selection: $date, in: Date(timeIntervalSince1970: 1_790_050_000)..., displayedComponents: .date)
                DatePicker("Off", selection: $date, displayedComponents: .date).disabled(true)
                DatePicker("Compact", selection: $date, displayedComponents: .date).datePickerStyle(.compact)
            case 1:
                DatePicker("Graphical", selection: $date, displayedComponents: .date).datePickerStyle(.graphical).background(Box("e graphical"))
            case 2:
                DatePicker("Wheel", selection: $date, displayedComponents: .date).datePickerStyle(.wheel).background(Box("f wheel"))
            case 3:
                Form {
                    DatePicker("In a form", selection: $date, displayedComponents: .date)
                    ColorPicker("Color", selection: $color)
                    SecureField("Password", text: $secret)
                }
            default:
                ColorPicker("Color", selection: $color).background(Box("g color"))
                SecureField("Password", text: $secret).background(Box("h secure"))
                SecureField("Bordered", text: $secret).textFieldStyle(.roundedBorder).background(Box("i secure bordered"))
                TextEditor(text: $long).frame(height: 80).background(Box("j editor"))
                Menu("Menu") { Button("First") {}; Button("Second") {} }.background(Box("k menu"))
                Menu { Button("Third") {} } label: { Label("More", systemImage: "ellipsis") }.background(Box("l menu label"))
                Link("Link", destination: URL(string: "https://example.com")!).background(Box("m link"))
            }
        }
        .padding()
    }
}
