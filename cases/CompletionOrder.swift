import SwiftUI

struct CompletionOrder: View {
    @State private var x = 0.0
    @State private var y = 0.0
    @State private var shown = false
    var body: some View {
        VStack {
            Button("Two") {
                withAnimation(.linear(duration: 0.4)) { x += 10 } completion: { print("long ends") }
                withAnimation(.linear(duration: 0.2)) { y += 10 } completion: { print("short ends") }
            }
            Button("Criteria") {
                withAnimation(.bouncy, completionCriteria: .removed) { x += 10 } completion: { print("removed") }
                withAnimation(.bouncy, completionCriteria: .logicallyComplete) { y += 10 } completion: { print("logically complete") }
            }
            Button("Interrupted") {
                withAnimation(.linear(duration: 0.5)) { x += 100 } completion: { print("first ends") }
                Task { try? await Task.sleep(for: .seconds(0.1)); withAnimation(.linear(duration: 0.2)) { x -= 100 } completion: { print("second ends") } }
            }
            Button("Forever") { withAnimation(.linear(duration: 0.1).repeatForever()) { y += 10 } completion: { print("forever ends") } }
            Button("Show") {
                withAnimation(.linear(duration: 0.2)) { shown.toggle() } completion: { print("shown \(shown) ends") }
                print("after \(shown)")
            }
            Button("Chain") {
                withAnimation(.linear(duration: 0.1)) { x += 1 } completion: {
                    print("one ends")
                    withAnimation(.linear(duration: 0.1)) { x += 1 } completion: { print("two ends") }
                }
            }
            Color.clear.frame(width: 10, height: 10).offset(x: x, y: y)
            if shown {
                Text("shown").transition(.opacity).onAppear { print("appears") }.onDisappear { print("disappears") }
                    .task { print("task starts"); try? await Task.sleep(for: .seconds(60)); print("task ends, cancelled \(Task.isCancelled)") }
            }
        }
        .onChange(of: shown) { print("changed to \(shown)") }
    }
}
