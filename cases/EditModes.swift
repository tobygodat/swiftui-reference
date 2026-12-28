import SwiftUI

/// Prints each edit mode that a view reads, where it stands.
struct Mode: View {
    let place: String
    @Environment(\.editMode) private var mode
    var body: some View {
        Text("\(place) \(mode.map { "\($0.wrappedValue)" } ?? "nil")")
            .onChange(of: mode?.wrappedValue) { old, new in print(place, old.map { "\($0)" } ?? "nil", new.map { "\($0)" } ?? "nil") }
    }
}

struct EditModes: View {
    @Environment(\.editMode) private var outer
    @State private var names = ["Ada", "Bo", "Cy"]
    @State private var own = EditMode.inactive
    @State private var shows = false

    var body: some View {
        VStack(spacing: 0) {
            Text("root \(outer.map { "\($0.wrappedValue)" } ?? "nil")")
            Mode(place: "beside")
            NavigationStack {
                List {
                    Mode(place: "row")
                    ForEach(names, id: \.self) { name in Button("name \(name)") { print("tapped", name) } }
                        .onDelete { print("delete", Array($0)); names.remove(atOffsets: $0) }
                    NavigationLink("Push") { VStack { Mode(place: "pushed"); EditButton() } }
                    Button("Sheet") { shows = true }
                }
                .toolbar { EditButton() }
                .safeAreaInset(edge: .bottom) { Mode(place: "inset") }
            }
            .sheet(isPresented: $shows) { VStack { Mode(place: "sheet"); EditButton() } }
            VStack {
                Mode(place: "bound")
                EditButton()
                Button("Set") { own = own == .active ? .inactive : .active }
                Text("own \(own)")
            }
            .environment(\.editMode, $own)
            List { ForEach(names, id: \.self) { Text("fixed \($0)") }.onDelete { _ in } }
                .environment(\.editMode, .constant(.active)).frame(height: 200)
        }
    }
}
