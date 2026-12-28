import SwiftUI

struct Screen: View {
    let number: Int
    let level: Int
    @Binding var path: [Int]
    @State private var count = 0

    var body: some View {
        VStack {
            Text("Screen \(number) level \(level) count \(count)")
            Button("Add") { count += 1 }
            Button("Drop middle") { path.remove(at: 1) }
            Button("Drop two") { path.removeLast(2) }
            Button("Replace last") { path[path.count - 1] = 9 }
            Button("Swap all") { path = [7, 8] }
            Button("Root") { path = [] }
        }
        .navigationTitle("Screen \(number)")
        .onAppear { print("appear \(number)") }
        .onDisappear { print("disappear \(number)") }
        .task(id: number) {
            print("task \(number)")
            do { try await Task.sleep(for: .seconds(600)) } catch { print("~ cancelled \(number)") }
        }
    }
}

/// Which screens keep their state when the path changes in the middle or is replaced.
struct NavChanges: View {
    @State private var path: [Int] = []
    @State private var level = 0

    var body: some View {
        VStack(spacing: 0) {
            HStack { Button("Push 1 2 3") { path = [1, 2, 3] }; Button("Raise") { level += 1 }; Text("path \(path.map(String.init).joined(separator: ","))") }
            NavigationStack(path: $path) {
                Text("Home").navigationTitle("Home")
                    .navigationDestination(for: Int.self) { Screen(number: $0, level: level, path: $path) }
            }
        }
    }
}
