import SwiftUI

/// Which color the label of a prominent button gets when the app sets a label color, a tint, both or neither.
struct ProminentLabels: View {
    @State private var page = 0

    var body: some View {
        VStack(spacing: 10) {
            Button("Next") { page += 1 }.font(.body)
            if page == 0 {
                Button("H black on white") {}.buttonStyle(.borderedProminent).foregroundColor(.black).tint(.white)
                Button("H accent on white") {}.buttonStyle(.borderedProminent).foregroundColor(.accentColor).tint(.white)
                Button("H black") {}.buttonStyle(.borderedProminent).foregroundStyle(.black)
                VStack { Button("H outer black") {}.buttonStyle(.borderedProminent) }.foregroundColor(.black)
                Button {} label: { Text("H inner black").foregroundColor(.black) }.buttonStyle(.borderedProminent)
                Button("H on white") {}.buttonStyle(.borderedProminent).tint(.white)
                Button("H plain") {}.buttonStyle(.borderedProminent)
                Button("H on yellow") {}.buttonStyle(.borderedProminent).tint(.yellow)
            } else {
                Button("H bordered black") {}.buttonStyle(.bordered).foregroundColor(.black).tint(.red)
                Button("H bordered") {}.buttonStyle(.bordered).tint(.red)
                Button("H glass black") {}.buttonStyle(.glassProminent).foregroundColor(.black).tint(.white)
                Button("H glass on white") {}.buttonStyle(.glassProminent).tint(.white)
                Button("H off") {}.buttonStyle(.borderedProminent).foregroundColor(.black).tint(.white).disabled(true)
                Button(role: .destructive) {} label: { Text("H delete") }.buttonStyle(.borderedProminent).foregroundColor(.black)
            }
        }
        .font(.system(size: 28, weight: .black))
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(red: 0, green: 0.6, blue: 0))
    }
}
