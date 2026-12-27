import SwiftUI

struct Detail: View {
    let number: Int
    @Binding var path: [Int]
    @State private var count = 0

    var body: some View {
        VStack {
            Text("Detail \(number) count \(count)")
            Button("Add") { count += 1 }
            Button("Push same") { path.append(number) }
            Button("Pop to root") { path = [] }
        }
        .navigationTitle("Screen \(number)")
        .onAppear { print("appear \(number), path \(path)") }
        .onDisappear { print("disappear \(number), path \(path)") }
    }
}

struct NavigationPushPop: View {
    @State private var path: [Int] = []
    @State private var rootCount = 0

    var body: some View {
        NavigationStack(path: $path) {
            VStack {
                Text("Root count \(rootCount)")
                Button("Add to root") { rootCount += 1 }
                NavigationLink("Open 1", value: 1)
                Button("Open 1, 2, 3") { path = [1, 2, 3] }
            }
            .navigationTitle("Home")
            .navigationDestination(for: Int.self) { Detail(number: $0, path: $path) }
            .onAppear { print("appear root, path \(path)") }
            .onDisappear { print("disappear root, path \(path)") }
        }
        .onChange(of: path) { old, new in print("path \(old) to \(new)") }
    }
}
