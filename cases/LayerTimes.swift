import SwiftUI
import UIKit

private final class Box: UIView {
    let inner = CALayer()
    override init(frame: CGRect) { super.init(frame: frame); layer.addSublayer(inner) }
    required init?(coder: NSCoder) { fatalError() }
}

private struct Boxed: UIViewRepresentable {
    func makeUIView(context: Context) -> Box { let box = Box(); LayerTimes.box = box; return box }
    func updateUIView(_ view: Box, context: Context) {}
}

@MainActor private final class Ticker: NSObject {
    var link: CADisplayLink!
    var count = 0
    let name: String
    let ends: () -> Void
    init(_ name: String, ends: @escaping () -> Void, _ change: (CADisplayLink) -> Void) {
        self.name = name
        self.ends = ends
        super.init()
        link = CADisplayLink(target: self, selector: #selector(tick))
        change(link)
        link.add(to: .main, forMode: .common)
    }
    @objc func tick() {
        count += 1
        guard count == 10 else { return }
        print(name, "duration", (link.duration * 1000).rounded(), "ahead", ((link.targetTimestamp - link.timestamp) * 1000).rounded(), "preferred", link.preferredFramesPerSecond)
        link.invalidate()
        ends()
    }
}

/// When a transaction's completion runs, which settings an inner one takes over, and the times of a display link.
struct LayerTimes: View {
    fileprivate static var box: Box!
    @State private var tickers: [Ticker] = []
    @State private var ended = "none"

    private func run(_ name: String, duration: Double = 0.4, _ change: () -> Void) {
        let start = CACurrentMediaTime()
        CATransaction.begin()
        CATransaction.setAnimationDuration(duration)
        CATransaction.setCompletionBlock { print(name, "completes", CACurrentMediaTime() - start < 0.2 ? "at once" : "after the animation"); ended = name }
        change()
        CATransaction.commit()
        print(name, "committed")
    }

    var body: some View {
        VStack {
            Text("Ended \(ended)")
            Button("Nothing") { run("nothing") {} }
            Button("Own layer") { run("own layer") { Self.box.layer.opacity = Self.box.layer.opacity == 1 ? 0.5 : 1 } }
            Button("Sublayer") { run("sublayer") { let layer = Self.box.inner; layer.opacity = layer.opacity == 1 ? 0.5 : 1 } }
            Button("Nested") {
                CATransaction.begin()
                CATransaction.setAnimationDuration(3)
                CATransaction.setDisableActions(true)
                CATransaction.begin()
                print("inner", CATransaction.animationDuration(), CATransaction.disableActions())
                CATransaction.setAnimationDuration(1)
                CATransaction.setDisableActions(false)
                print("inner set", CATransaction.animationDuration(), CATransaction.disableActions())
                CATransaction.commit()
                print("outer", CATransaction.animationDuration(), CATransaction.disableActions())
                CATransaction.commit()
                print("outside", CATransaction.animationDuration(), CATransaction.disableActions())
            }
            Button("Links") { tickers = [Ticker("default", ends: { ended = "default" }) { _ in }] }
            Button("Thirty") { tickers = [Ticker("thirty", ends: { ended = "thirty" }) { $0.preferredFramesPerSecond = 30 }] }
            Button("Range") { tickers = [Ticker("range", ends: { ended = "range" }) { $0.preferredFrameRateRange = CAFrameRateRange(minimum: 10, maximum: 30, preferred: 20) }] }
            Boxed().frame(width: 100, height: 40)
        }
    }
}
