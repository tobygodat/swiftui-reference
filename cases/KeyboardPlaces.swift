import SwiftUI

/// Where the keyboard leaves fields, bars, tabs, sheets and centred content. Needs real touches.
struct KeyboardPlaces: View {
    @State private var scene = ""
    @State private var text = ""
    @State private var sheet = false
    @FocusState private var focused: Bool

    private var field: some View { TextField("Street", text: $text).focused($focused) }
    private var done: some View { Button("Leave") { focused = false } }

    var body: some View {
        Group {
            switch scene {
            case "form":
                Form {
                    ForEach(1..<12) { Text("Line \($0)") }
                    field
                    Text("After")
                }
                .overlay(alignment: .topTrailing) { done }
            case "scroll":
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(1..<16) { Text("Line \($0)").frame(height: 44) }
                        field.frame(height: 44)
                        ForEach(16..<20) { Text("Line \($0)").frame(height: 44) }
                    }
                }
                .overlay(alignment: .topTrailing) { done }
            case "chat":
                List(1..<30) { Text("Line \($0)") }
                .overlay(alignment: .topTrailing) { done }
                .safeAreaInset(edge: .bottom) { field.padding(12).background(.yellow) }
            case "bars":
                NavigationStack {
                    VStack { field; done; Spacer(); Text("Foot") }
                        .navigationTitle("Bars")
                        .toolbar {
                            ToolbarItem(placement: .bottomBar) { Button("Low") {} }
                            ToolbarItem(placement: .keyboard) { Button("Above") {} }
                        }
                }
            case "tabs":
                TabView {
                    Tab("Home", systemImage: "house") { VStack { field; done; Spacer(); Text("Foot") } }
                    Tab("Other", systemImage: "star") { Text("Second") }
                }
            case "centered": centered
            case "ignored": centered.ignoresSafeArea(.keyboard)
            case "all edges": centered.ignoresSafeArea()
            case "medium", "large":
                Text("Under").sheet(isPresented: $sheet) {
                    VStack { field; done; Spacer(); Text("Foot") }
                        .padding()
                        .presentationDetents(scene == "medium" ? [.medium] : [.large])
                }
            case "number": pad(.numberPad)
            case "decimal": pad(.decimalPad)
            case "email": pad(.emailAddress)
            case "plain": pad(.default)
            default:
                VStack {
                    ForEach(["form", "scroll", "chat", "bars", "tabs", "centered", "ignored", "all edges", "medium", "large", "number", "decimal", "email", "plain"], id: \.self) { name in
                        Button(name) { scene = name; sheet = name == "medium" || name == "large" }
                    }
                }
            }
        }
        .onChange(of: focused) { print("focused \(focused)") }
    }

    private var centered: some View {
        VStack { Text("Top"); field; done; Text("Foot") }.frame(maxWidth: .infinity, maxHeight: .infinity).background(.yellow)
    }

    private func pad(_ type: UIKeyboardType) -> some View {
        VStack { field.keyboardType(type); done; Spacer(); Text("Foot") }
    }
}
