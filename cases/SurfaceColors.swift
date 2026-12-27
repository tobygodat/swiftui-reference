import SwiftUI
import UIKit

extension View {
    func called(_ name: String) -> some View { accessibilityElement().accessibilityLabel(name) }
}

/// The surfaces that iOS paints by itself, in light and dark. The steps read their colors from the screen.
struct SurfaceColors: View {
    @State private var page = "controls"
    @State private var street = ""
    @State private var list = false
    @State private var plain = false
    @State private var half = false
    @State private var alert = false

    private let grounds: [String: Color] = ["white": .white, "black": .black, "blue": Color(red: 0.2, green: 0.5, blue: 0.8)]
    private let materials: [(String, Material)] = [
        ("ultra thin", .ultraThinMaterial), ("thin", .thinMaterial), ("regular", .regularMaterial),
        ("thick", .thickMaterial), ("ultra thick", .ultraThickMaterial),
    ]

    var body: some View {
        ZStack {
            (grounds[page] ?? Color.clear).ignoresSafeArea()
            VStack(spacing: 14) {
                HStack {
                    Button("Dark") {
                        for case let scene as UIWindowScene in UIApplication.shared.connectedScenes {
                            for window in scene.windows { window.overrideUserInterfaceStyle = .dark }
                        }
                    }
                    ForEach(["white", "black", "blue"], id: \.self) { name in Button(name) { page = name } }
                }
                if page == "controls" {
                    HStack {
                        Button("List sheet") { list = true }
                        Button("Plain sheet") { plain = true }
                        Button("Half sheet") { half = true }
                        Button("Alert") { alert = true }
                    }
                    Color(red: 0.2, green: 0.5, blue: 0.8).frame(width: 200, height: 40).called("known 3380cc")
                    TextField("Street", text: $street).textFieldStyle(.roundedBorder).frame(width: 300)
                    ProgressView(value: 0.3).frame(width: 300).accessibilityLabel("progress")
                    Toggle("Switch", isOn: .constant(false)).frame(width: 300)
                    List { Text("Grouped row") }.frame(height: 160)
                } else {
                    ForEach(materials, id: \.0) { name, material in
                        Rectangle().fill(material).frame(width: 340, height: 100).called(name)
                    }
                }
            }
        }
        .sheet(isPresented: $list) { List { Text("Sheet row") } }
        .sheet(isPresented: $plain) { Text("Plain content") }
        .sheet(isPresented: $half) { Text("Half content").presentationDetents([.medium]) }
        .alert("Notice", isPresented: $alert) { Button("Fine") { } } message: { Text("Message") }
    }
}
