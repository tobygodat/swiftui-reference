import SwiftUI
struct Loader: View {
    let id: Int
    @State private var text = "loading"
    @State private var ran = 0
    var body: some View {
        VStack {
            Text("Loader \(id) \(text)")
            Text("Ran \(ran)")
        }
        .task { print("task begins, id \(id)"); ran += 1; await Task.yield(); text = "ready"; print("task ends") }
        .task(id: id) {
            print("id \(id) begins")
            do { try await Task.sleep(for: .milliseconds(50)); text = "loaded \(id)"; print("id \(id) ends") }
            catch { print("id \(id) cancelled \(Task.isCancelled)") }
        }
        .onAppear { print("appear") }
        .onDisappear { print("disappear") }
    }
}

struct TaskUse: View {
    @State private var id = 0
    @State private var passes = 0
    @State private var hidden = false
    var body: some View {
        VStack {
            Text("Passes \(passes)")
            if !hidden { Loader(id: id) }
            Button("Load") { passes += 1 }
            Button("Next") { id += 1 }
            Button("Hide") { hidden.toggle() }
        }
    }
}
