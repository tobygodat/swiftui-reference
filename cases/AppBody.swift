import Observation
import SwiftUI

final class Shared: ObservableObject {
    @Published var value = 0
    init() { print("make shared") }
}

@Observable final class Watched {
    var value = 0
    init() { print("make watched") }
}

struct Child: View {
    let counter: Int
    var body: some View {
        let _ = print("child body, counter \(counter)")
        Text("Child \(counter)")
    }
}

struct Still: View {
    var body: some View {
        let _ = print("still body")
        Text("Still")
    }
}

/// Gets the app's three values as plain numbers. It holds the objects only to change them, and never reads or observes them.
struct Root: View {
    let state: Int, shared: Int, watched: Int
    @Binding var stateToChange: Int
    let sharedToChange: Shared
    let watchedToChange: Watched
    @State private var counter = 0

    var body: some View {
        let _ = print("root body, state \(state) shared \(shared) watched \(watched) counter \(counter)")
        VStack {
            Text("State \(state), shared \(shared), watched \(watched)")
            Child(counter: counter)
            Still()
            Button("Counter \(counter)") { counter += 1 }
            Button("Change state") { stateToChange += 1 }
            Button("Change shared") { sharedToChange.value += 1 }
            Button("Change watched") { watchedToChange.value += 1 }
            Button("Change all") { stateToChange += 1; sharedToChange.value += 1; watchedToChange.value += 1 }
            Button("Same state") { stateToChange = state }
        }
        .onAppear { print("root appears") }
        .onDisappear { print("root disappears") }
        .onChange(of: counter) { print("counter \($0) to \($1)") }
        .onChange(of: state) { print("state \($0) to \($1)") }
        .onChange(of: shared) { print("shared \($0) to \($1)") }
        .onChange(of: watched) { print("watched \($0) to \($1)") }
    }
}

@main struct AppBody: App {
    @State private var state = 0
    @StateObject private var shared = Shared()
    @State private var watched = Watched()

    init() { print("app init") }

    var body: some Scene {
        let _ = print("app body, state \(state) shared \(shared.value) watched \(watched.value)")
        WindowGroup {
            Root(state: state, shared: shared.value, watched: watched.value,
                 stateToChange: $state, sharedToChange: shared, watchedToChange: watched)
        }
    }
}
