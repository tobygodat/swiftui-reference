import Foundation
import Observation
import SwiftUI

@Observable final class Model: @unchecked Sendable { var count = 0; var isOver = false }
@MainActor enum Gate { static var isArmed = false }

struct ObservedGapSteps: View {
    @State private var model = Model()
    var body: some View {
        let count = model.count, isOver = model.isOver
        let _ = print("body reads count \(count), isOver \(isOver)")
        let _ = change()
        Text("Count \(count)")
        Text(isOver ? "Over" : "Running")
        Button("Start") {
            Gate.isArmed = true; model.count += 1
            print("tapped")
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { print("0.1 s later") }
        }
    }
    /// Another thread sets isOver after this body has read it and before the body returns.
    func change() {
        guard Gate.isArmed else { return }
        Gate.isArmed = false
        let model = model, done = DispatchSemaphore(value: 0)
        Thread.detachNewThread { model.isOver = true; done.signal() }
        done.wait()
        print("isOver is set")
    }
}
