import SwiftUI

func name(_ phase: ScenePhase) -> String {
    switch phase {
    case .active: "active"
    case .inactive: "inactive"
    case .background: "background"
    @unknown default: "other"
    }
}

/// Where apps listen for the scene phase, and what each place hears from launch on.
@main struct PhaseStart: App {
    @Environment(\.scenePhase) private var phase
    var body: some Scene {
        WindowGroup {
            Root().onChange(of: phase) { old, new in print("app, on the view: \(name(old)) to \(name(new))") }
        }
        .onChange(of: phase) { old, new in print("app, on the scene: \(name(old)) to \(name(new))") }
    }
}

struct Root: View {
    @Environment(\.scenePhase) private var phase
    @State private var sheet = false
    @State private var late = false
    var body: some View {
        VStack {
            Text("Root \(name(phase))")
            Button("Late") { late = true }
            Button("Sheet") { sheet = true }
            if late { Inside(place: "late") }
        }
        .onAppear { print("view appears \(name(phase))") }
        .task { print("view task \(name(phase))") }
        .onChange(of: phase) { old, new in print("view: \(name(old)) to \(name(new))") }
        .sheet(isPresented: $sheet) { Inside(place: "sheet") }
    }
}

struct Inside: View {
    let place: String
    @Environment(\.scenePhase) private var phase
    var body: some View {
        Text("\(place) \(name(phase))")
            .onAppear { print("\(place) appears \(name(phase))") }
            .onChange(of: phase, initial: true) { old, new in print("\(place): \(name(old)) to \(name(new))") }
    }
}
