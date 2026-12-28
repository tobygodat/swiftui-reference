import SwiftUI
import UIKit

/// What an alert, a dialog and a sheet do to the screen behind them, and their own colors.
struct PresentationColors: View {
    @State private var alert = false
    @State private var dialog = false
    @State private var half = false
    @State private var large = false

    var body: some View {
        VStack(spacing: 30) {
            HStack(spacing: 0) { Color.white; Color.black; Color(red: 0.5, green: 0.5, blue: 0.5) }.frame(height: 160)
            Button("Dark") {
                for case let scene as UIWindowScene in UIApplication.shared.connectedScenes {
                    for window in scene.windows { window.overrideUserInterfaceStyle = .dark }
                }
            }
            Button("Alert") { alert = true }
            Button("Half sheet") { half = true }
            Button("Large sheet") { large = true }
            Spacer()
            Button("Dialog") { dialog = true }.padding(.bottom, 60)
        }
        .ignoresSafeArea()
        .alert("Notice", isPresented: $alert) {
            Button("Normal") { }
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) { }
        } message: { Text("Message") }
        .confirmationDialog("Question", isPresented: $dialog, titleVisibility: .visible) {
            Button("Normal") { }
            Button("Delete", role: .destructive) { }
            Button("Cancel", role: .cancel) { }
        }
        .sheet(isPresented: $half) { Text("Half content").presentationDetents([.medium]) }
        .sheet(isPresented: $large) { Text("Large content") }
    }
}
