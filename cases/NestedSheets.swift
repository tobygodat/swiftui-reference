import SwiftUI
import UIKit

struct Second: View {
    var body: some View { ZStack { Color(red: 1, green: 1, blue: 1).ignoresSafeArea(); Text("Second") } }
}

struct First: View {
    @State private var second = false
    @State private var half = false
    var body: some View {
        ZStack {
            Color(red: 1, green: 0.6, blue: 0.2).ignoresSafeArea()
            VStack {
                Text("First")
                Button("Open second") { second = true }
                Button("Open half") { half = true }
            }
        }
        .sheet(isPresented: $second) { Second() }
        .sheet(isPresented: $half) { Second().presentationDetents([.medium]) }
    }
}

/// What shows above a sheet and above a sheet that a sheet opened: how dark the screen is, and where the first sheet is.
struct NestedSheets: View {
    @State private var first = false
    var body: some View {
        ZStack {
            Color(red: 0.2, green: 0.5, blue: 0.8).ignoresSafeArea()
            VStack {
                Button("Dark") {
                    for case let scene as UIWindowScene in UIApplication.shared.connectedScenes {
                        for window in scene.windows { window.overrideUserInterfaceStyle = .dark }
                    }
                }
                Button("Open first") { first = true }
            }
        }
        .sheet(isPresented: $first) { First() }
    }
}
