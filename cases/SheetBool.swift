import SwiftUI
@MainActor final class Shared: ObservableObject { @Published var count = 0 }

struct Page: View {
    @Binding var shown: Bool
    @State private var count = 0
    @EnvironmentObject private var shared: Shared
    @Environment(\.dismiss) private var dismiss
    @Environment(\.presentationMode) private var mode
    @Environment(\.isPresented) private var presented
    var body: some View {
        VStack {
            Text("Page \(count) shared \(shared.count) \(mode.wrappedValue.isPresented) \(presented)")
            Button("Add") { count += 1; shared.count += 1 }
            Button("Close by binding") { shown = false; print("binding set") }
            Button("Close by dismiss") { dismiss(); print("dismiss called, shown \(shown)") }
            Button("Close by mode") { mode.wrappedValue.dismiss(); print("mode called, shown \(shown)") }
        }
        .onAppear { print("page appear") }
        .onDisappear { print("page disappear") }
        .task { print("page task") }
    }
}

struct SheetBool: View {
    @StateObject private var shared = Shared()
    @State private var shown = false
    var body: some View {
        VStack {
            Text("Root shared \(shared.count)")
            Button("Open") { shown = true }
        }
        .sheet(isPresented: $shown, onDismiss: { print("onDismiss, shown \(shown)") }) { Page(shown: $shown) }
        .environmentObject(shared)
        .onChange(of: shown) { print("shown \(shown)") }
        .onAppear { print("root appear") }
        .onDisappear { print("root disappear") }
    }
}
