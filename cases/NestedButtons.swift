import SwiftUI

/// Buttons inside the label of a link or of another button.
struct NestedButtons: View {
    @State private var page = 0

    @ViewBuilder func inner(_ name: String) -> some View { Button("in \(name)") { print("inner \(name)") } }

    var body: some View {
        NavigationStack {
            Group {
                switch page {
                case 0:
                    VStack(spacing: 10) {
                        NavigationLink(value: "a") { HStack { Text("Link a"); Spacer(); inner("a") } }
                        NavigationLink(value: "b") { HStack { Text("Link b"); Spacer(); inner("b").buttonStyle(.plain) } }.buttonStyle(.plain)
                        NavigationLink(value: "c") { HStack { Text("Link c"); Spacer(); inner("c").buttonStyle(.borderless) } }
                        Button { print("outer d") } label: { HStack { Text("Button d"); Spacer(); inner("d") } }
                        Button { print("outer e") } label: { HStack { Text("Button e"); Spacer(); Text("tapped e").onTapGesture { print("inner e") } } }
                        Button { print("outer f") } label: { HStack { Text("Button f"); Spacer(); Toggle("switch f", isOn: .constant(false)).labelsHidden() } }
                    }
                default:
                    List {
                        NavigationLink(value: "g") { HStack { Text("Link g"); Spacer(); inner("g") } }
                        NavigationLink(value: "h") { HStack { Text("Link h"); Spacer(); inner("h").buttonStyle(.plain) } }
                        NavigationLink(value: "i") { HStack { Text("Link i"); Spacer(); inner("i").buttonStyle(.borderless) } }
                        Button { print("outer j") } label: { HStack { Text("Button j"); Spacer(); inner("j") } }
                        Button { print("outer k") } label: { HStack { Text("Button k"); Spacer(); inner("k").buttonStyle(.borderless) } }
                    }
                }
            }
            .navigationDestination(for: String.self) { name in Text("Opened \(name)").onAppear { print("opened \(name)") } }
            .toolbar { Button("Next") { page += 1 } }
        }
    }
}
