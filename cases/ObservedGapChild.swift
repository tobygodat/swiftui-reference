import Foundation
import Observation
import SwiftUI

@Observable final class Model: @unchecked Sendable { var count = 0; var isOver = false }
@MainActor enum Gate { static var isArmed = false }

struct Reader: View {
    let model: Model
    var body: some View {
        let count = model.count, isOver = model.isOver
        let _ = change()
        Text("Count \(count)")
        Text(isOver ? "Over" : "Running")
    }
    /// Another thread sets isOver after this body has read it and before the body returns.
    func change() {
        guard Gate.isArmed else { return }
        Gate.isArmed = false
        let model = model, done = DispatchSemaphore(value: 0)
        Thread.detachNewThread { model.isOver = true; done.signal() }
        done.wait()
    }
}

/// The same as ObservedGap, but a child view reads the model and waits for the change.
struct ObservedGapChild: View {
    @State private var model = Model()
    var body: some View {
        Reader(model: model)
        Button("Start") { Gate.isArmed = true; model.count += 1 }
    }
}
