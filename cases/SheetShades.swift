import SwiftUI
import UIKit

extension View {
    func called(_ name: String) -> some View { accessibilityElement().accessibilityLabel(name) }
}

struct Shades: View {
    let field: String
    @State private var street = ""
    var body: some View {
        VStack(spacing: 6) {
            Color(.systemBackground).frame(width: 200, height: 40).called("system")
            Color(.secondarySystemBackground).frame(width: 200, height: 40).called("secondary")
            Color(.tertiarySystemBackground).frame(width: 200, height: 40).called("tertiary")
            Color(.systemGroupedBackground).frame(width: 200, height: 40).called("grouped")
            Color(.secondarySystemGroupedBackground).frame(width: 200, height: 40).called("secondary grouped")
            Color(.tertiarySystemGroupedBackground).frame(width: 200, height: 40).called("tertiary grouped")
            Color(.systemGray6).frame(width: 200, height: 40).called("gray 6")
            TextField(field, text: $street).textFieldStyle(.roundedBorder).frame(width: 200).padding(20)
                .background(Color(red: 0.2, green: 0.5, blue: 0.8))
        }
    }
}

/// The system backgrounds and a rounded field on the screen and on a sheet, which is lighter in dark mode.
struct SheetShades: View {
    @State private var full = false
    @State private var half = false

    var body: some View {
        VStack {
            HStack {
                Button("Dark") {
                    for case let scene as UIWindowScene in UIApplication.shared.connectedScenes {
                        for window in scene.windows { window.overrideUserInterfaceStyle = .dark }
                    }
                }
                Button("Full") { full = true }
                Button("Half") { half = true }
            }
            Shades(field: "Street")
        }
        .sheet(isPresented: $full) { Shades(field: "Town") }
        .sheet(isPresented: $half) { Shades(field: "Town").presentationDetents([.fraction(0.75)]) }
    }
}
