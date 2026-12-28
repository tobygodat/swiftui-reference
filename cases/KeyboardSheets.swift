import SwiftUI

private struct Entry: View {
    @State private var text = ""
    @FocusState private var focused: Bool
    var body: some View {
        VStack { TextField("Street", text: $text).focused($focused); Button("Leave") { focused = false }; Spacer(); Text("Foot") }
            .padding()
            .onChange(of: focused) { print("focused \(focused)") }
    }
}

/// Where a sheet and its text at the bottom stand before, while and after a field in it has the keyboard. Needs real touches.
struct KeyboardSheets: View {
    @State private var medium = false
    @State private var large = false
    var body: some View {
        VStack { Button("medium") { medium = true }; Button("large") { large = true } }
            .sheet(isPresented: $medium) { Entry().presentationDetents([.medium]) }
            .sheet(isPresented: $large) { Entry() }
    }
}
