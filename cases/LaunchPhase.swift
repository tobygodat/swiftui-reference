import SwiftUI

/// Which scene phases a view and its actions see from launch on.
struct LaunchPhase: View {
    @Environment(\.scenePhase) private var phase
    @State private var log: [String] = []
    var body: some View {
        VStack {
            Text("Log " + log.joined(separator: " "))
            Text("Now \(name(phase))")
            Button("Next") { log.append("tap") }
        }
        .onAppear { log.append("appear-" + name(phase)) }
        .onChange(of: phase, initial: true) { old, new in log.append(name(old) + ">" + name(new)) }
    }
    private func name(_ phase: ScenePhase) -> String {
        switch phase {
        case .active: "active"
        case .inactive: "inactive"
        case .background: "background"
        @unknown default: "other"
        }
    }
}
