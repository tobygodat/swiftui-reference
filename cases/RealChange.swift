import SwiftUI

/// Notes the numbers that an animation gives on the real clock, and prints them for fixed times after the second change.
@MainActor final class Log {
    static let shared = Log()
    var start = Date()
    var seen: [(time: Double, x: Double)] = []

    func print(_ name: String) {
        let places = stride(from: 0.0, through: 1.2, by: 0.05).map { time -> String in
            guard let after = seen.firstIndex(where: { $0.time >= time }) else { return String(format: "%.0f", seen.last?.x ?? -1) }
            guard after > 0 else { return String(format: "%.0f", seen[0].x) }
            let (a, b) = (seen[after - 1], seen[after])
            return String(format: "%.0f", a.x + (b.x - a.x) * (time - a.time) / max(b.time - a.time, 1e-6))
        }
        Swift.print("\(name): \(places.joined(separator: " "))")
    }
}

struct Follow: ViewModifier, Animatable {
    var animatableData: Double
    func body(content: Content) -> some View {
        let _ = Log.shared.seen.append((Date().timeIntervalSince(Log.shared.start), animatableData))
        content.offset(x: animatableData)
    }
}

struct RealChange: View {
    @State private var on = false
    @State private var done = 0

    private func run(_ name: String, _ first: Animation, _ second: Animation) -> some View {
        Button(name) {
            Task {
                var plain = Transaction()
                plain.disablesAnimations = true
                withTransaction(plain) { on = false }
                try? await Task.sleep(for: .seconds(0.3))
                Log.shared.start = Date()
                Log.shared.seen = []
                withAnimation(first) { on = true }
                try? await Task.sleep(for: .seconds(0.4))
                withAnimation(second) { on = false }
                try? await Task.sleep(for: .seconds(2))
                Log.shared.print(name)
                done += 1
            }
        }
    }

    var body: some View {
        VStack {
            run("linear bouncy", .linear(duration: 1), .bouncy(duration: 0.6))
            run("ease smooth", .easeInOut(duration: 1), .smooth(duration: 1))
            run("smooth bouncy", .smooth(duration: 1), .bouncy(duration: 0.6))
            run("smooth smooth", .smooth(duration: 1), .smooth(duration: 1))
            Text("done \(done)")
            Color.gray.frame(width: 20, height: 20).modifier(Follow(animatableData: on ? 300 : 0)).frame(width: 320, alignment: .leading)
        }
    }
}
