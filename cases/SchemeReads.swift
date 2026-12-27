import SwiftUI

struct Reader: View {
    let name: String
    @Environment(\.colorScheme) private var scheme
    var body: some View { Text("\(name) \(scheme == .dark ? "dark" : "light")") }
}

struct SchemeReads: View {
    @Environment(\.colorScheme) private var scheme
    @State private var wanted: ColorScheme?
    @State private var second: ColorScheme?
    @State private var inner = ColorScheme.dark
    @State private var sheet = false
    @State private var sheetWants: ColorScheme?

    var body: some View {
        VStack {
            Text("root \(scheme == .dark ? "dark" : "light")")
            Reader(name: "plain")
            Reader(name: "old").colorScheme(inner)
            Reader(name: "written").environment(\.colorScheme, inner)
            Reader(name: "both").environment(\.colorScheme, .light).colorScheme(.dark)
            Reader(name: "wants").preferredColorScheme(wanted)
            Reader(name: "second wants").preferredColorScheme(second)
            VStack { Reader(name: "in dark"); Reader(name: "back").colorScheme(.light) }.colorScheme(.dark)
            Button("Want dark") { wanted = .dark }
            Button("Want light") { wanted = .light }
            Button("Want nothing") { wanted = nil }
            Button("Second dark") { second = .dark }
            Button("Second nothing") { second = nil }
            Button("Flip inner") { inner = inner == .dark ? .light : .dark }
            Button("Sheet") { sheet = true }
            Button("Dark sheet") { sheetWants = .dark; sheet = true }
        }
        .onChange(of: scheme) { print("root scheme \($0) to \($1)") }
        .sheet(isPresented: $sheet) {
            VStack {
                Reader(name: "sheet")
                Button("Close") { sheet = false }
            }.preferredColorScheme(sheetWants)
        }
    }
}
