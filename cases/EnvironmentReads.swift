import SwiftUI

// Which bodies run when an environment value or object changes, below views that do not read it.

private struct LevelKey: EnvironmentKey { static let defaultValue = 0 }
extension EnvironmentValues { var level: Int { get { self[LevelKey.self] } set { self[LevelKey.self] = newValue } } }

final class Session: ObservableObject { @Published var user = "none" }

struct ReadsLevel: View {
    @Environment(\.level) private var level
    var body: some View { let _ = print("ReadsLevel.body"); Text("Level \(level)") }
}
struct IgnoresLevel: View {
    @Environment(\.level) private var level
    var body: some View { let _ = print("IgnoresLevel.body"); Text("Ignores") }
}
struct Between: View {
    var body: some View { let _ = print("Between.body"); ReadsLevel(); IgnoresLevel(); ReadsSession() }
}
struct ReadsSession: View {
    @EnvironmentObject private var session: Session
    var body: some View { let _ = print("ReadsSession.body"); Text("User \(session.user)") }
}

struct EnvironmentReads: View {
    @State private var level = 1
    @State private var other = 0
    @StateObject private var session = Session()
    var body: some View {
        let _ = print("EnvironmentReads.body")
        VStack {
            Between().environment(\.level, level)
            Button("Level up") { level += 1 }
            Button("Other \(other)") { other += 1 }
            Button("Sign in") { session.user = "Ann" }
        }
        .environmentObject(session)
    }
}
