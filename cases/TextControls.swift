import SwiftUI

/// Controls whose size comes from their text.
struct TextControls: View {
    @State private var page = 0
    @State private var on = true
    @State private var name = ""

    var body: some View {
        VStack(spacing: 8) {
            Button("Next page") { page += 1 }
            switch page {
            case 0:
                Button("Save changes") {}
                Button("Create account") {}.buttonStyle(.bordered)
                Button("Continue") {}.buttonStyle(.borderedProminent)
                Button("Not now") {}.buttonStyle(.bordered).font(.footnote)
                Button("Watch the trailer") {}.buttonStyle(.borderedProminent).font(.title3)
                Button { } label: { Text("Get started").font(.headline).padding().background(Color.blue) }
                Button { } label: { Text("Full width").frame(maxWidth: .infinity) }.buttonStyle(.borderedProminent)
                Button("Add this long title to the reading list and tell everyone about it") {}.buttonStyle(.bordered).frame(width: 220)
                HStack { Button("Cancel") {}.buttonStyle(.bordered); Button("Send invitation") {}.buttonStyle(.borderedProminent) }
            default:
                Toggle("Weekly digest", isOn: $on)
                Toggle("Send me a summary of everything that happened while I was away", isOn: $on)
                Toggle("Compact", isOn: $on).fixedSize()
                TextField("Full name", text: $name)
                TextField("Street and number", text: $name).textFieldStyle(.roundedBorder)
                TextField("Zip code", text: $name).fixedSize()
                HStack(alignment: .firstTextBaseline) { Text("42").font(.system(size: 48, weight: .bold)); Text("minutes").font(.subheadline) }
                Text("New").font(.caption.weight(.bold)).padding(.horizontal, 8).padding(.vertical, 4).background(Color.red)
                Text("Limited offer").font(.caption2).padding(6).background(Color.yellow)
            }
        }
        .padding()
    }
}
