import SwiftUI

enum Phase: CaseIterable { case start, middle, end }

struct PhaseOrder: View {
    @State private var count = 0
    @State private var keys = 0
    @State private var forever = false
    @State private var clock = false
    @State private var dates: [Double] = []
    var body: some View {
        VStack {
            Text("count \(count), keys \(keys)")
            Button("Phases") { count += 1; print("tapped") }
            Button("Keys") { keys += 1 }
            Button("Forever") { forever.toggle() }
            Button("Clock") { clock.toggle() }
            PhaseAnimator(Phase.allCases, trigger: count) { phase in
                let _ = print("shows \(phase)")
                Text("phase \(phase)")
            } animation: { phase in
                let _ = print("animation for \(phase)")
                return .linear(duration: 0.2)
            }
            Text("modified").phaseAnimator([0.0, 40], trigger: count) { content, x in content.offset(x: x) }
            Text("keyframes").keyframeAnimator(initialValue: 0.0, trigger: keys) { content, x in content.offset(x: x) } keyframes: { x in
                let _ = print("keyframes from \(x)")
                LinearKeyframe(60, duration: 0.2)
                LinearKeyframe(20, duration: 0.2)
            }
            if forever {
                PhaseAnimator([1, 2, 3]) { phase in
                    let _ = seen(phase)
                    Color.clear.frame(width: 10, height: 10)
                } animation: { _ in .linear(duration: 0.1) }
            }
            if clock {
                let start = Date(timeIntervalSinceNow: 0.2)
                TimelineView(.explicit([start, start + 0.2, start + 0.4])) { context in
                    let _ = print("explicit \(((context.date.timeIntervalSince(start)) * 10).rounded() / 10) \(context.cadence)")
                    Text("explicit")
                }
            }
        }
    }

    func seen(_ phase: Int) {
        guard dates.count == 0, Self.phases.count < 8 else { return }
        Self.phases.append(phase)
        if Self.phases.count == 8 { print("phases \(Self.phases)") }
    }
    @MainActor static var phases: [Int] = []
}
